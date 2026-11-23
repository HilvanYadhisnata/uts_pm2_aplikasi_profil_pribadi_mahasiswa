import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/profile.dart';
import '../theme/app_theme.dart';
import 'focus_ring.dart';

/// Kartu Tanda Mahasiswa 3D.
///
/// - Geser horizontal → kartu miring (rotasi Y, plus X dari posisi jari).
/// - Lepas → kartu memantul kembali datar.
/// - Ketuk → kartu berbalik 180° menampilkan sisi belakang.
///
/// Efek 3D murni dari [Transform] + [Matrix4] dengan perspektif; tanpa package.
class KtmCard extends StatefulWidget {
  const KtmCard({super.key, required this.profile});

  final Profile profile;

  /// Rasio kartu ID-1 (85,6 × 54 mm).
  static const double rasio = 85.6 / 54;

  @override
  State<KtmCard> createState() => _KtmCardState();
}

class _KtmCardState extends State<KtmCard> with TickerProviderStateMixin {
  static const double _maksMiring = 0.38; // radian (~22°)

  late final AnimationController _balik = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final AnimationController _pantul = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final AnimationController _masuk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  double _miringX = 0;
  double _miringY = 0;
  double _pantulDariX = 0;
  double _pantulDariY = 0;
  bool _sisiBelakang = false;

  @override
  void initState() {
    super.initState();
    _pantul.addListener(() {
      final t = Curves.elasticOut.transform(_pantul.value);
      setState(() {
        _miringX = _pantulDariX * (1 - t);
        _miringY = _pantulDariY * (1 - t);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animasi masuk sekali; dilewati jika pengguna mematikan animasi.
    if (_masuk.status == AnimationStatus.dismissed) {
      if (MediaQuery.of(context).disableAnimations) {
        _masuk.value = 1;
      } else {
        _masuk.forward();
      }
    }
  }

  @override
  void dispose() {
    _balik.dispose();
    _pantul.dispose();
    _masuk.dispose();
    super.dispose();
  }

  void _ketuk() {
    HapticFeedback.selectionClick();
    _sisiBelakang = !_sisiBelakang;
    if (MediaQuery.of(context).disableAnimations) {
      _balik.value = _sisiBelakang ? 1 : 0;
    } else {
      _sisiBelakang ? _balik.forward() : _balik.reverse();
    }
  }

  void _geser(DragUpdateDetails d, Size ukuran) {
    _pantul.stop();
    setState(() {
      _miringY = (_miringY + d.delta.dx / ukuran.width * 1.6).clamp(
        -_maksMiring,
        _maksMiring,
      );
      // Posisi vertikal jari menentukan kemiringan X.
      final relY = (d.localPosition.dy / ukuran.height - 0.5) * 2;
      _miringX = (-relY * _maksMiring * 0.6).clamp(-_maksMiring, _maksMiring);
    });
  }

  void _lepas() {
    _pantulDariX = _miringX;
    _pantulDariY = _miringY;
    _pantul.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebar = constraints.maxWidth;
        // Saat teks diperbesar, kartu ikut meninggi agar isi tidak terpotong
        // (WCAG 1.4.4). Pada skala normal rasio kartu tetap 85,6 × 54 mm.
        final skala = MediaQuery.textScalerOf(context).scale(16) / 16;
        final tinggi =
            lebar / KtmCard.rasio * (1 + math.max(0, skala - 1) * 1.2);
        final ukuran = Size(lebar, tinggi);

        return Semantics(
          button: true,
          label: _sisiBelakang
              ? 'Kartu mahasiswa, sisi belakang. Ketuk untuk membalik.'
              : 'Kartu mahasiswa ${widget.profile.nama}, NIM ${widget.profile.nim}. '
                    'Ketuk untuk membalik.',
          // Bisa difokus dengan Tab dan dibalik dengan Enter/Spasi (WCAG 2.1.1).
          child: FocusRing(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.group),
            ),
            child: FocusableActionDetector(
              actions: {
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (_) {
                    _ketuk();
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                onTap: _ketuk,
                onHorizontalDragUpdate: (d) => _geser(d, ukuran),
                onHorizontalDragEnd: (_) => _lepas(),
                onHorizontalDragCancel: _lepas,
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_balik, _masuk]),
                    builder: (context, _) => _kartu(ukuran),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _kartu(Size ukuran) {
    final masuk = Curves.easeOutCubic.transform(_masuk.value);
    final sudutBalik = Curves.easeInOutCubic.transform(_balik.value) * math.pi;
    final sudutY = _miringY + sudutBalik - (1 - masuk) * 0.55;
    final tampakBelakang = sudutBalik > math.pi / 2;

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0011) // perspektif
      ..rotateX(_miringX)
      ..rotateY(sudutY)
      ..scaleByDouble(0.94 + 0.06 * masuk, 0.94 + 0.06 * masuk, 1, 1);

    // Bayangan bergeser berlawanan arah kemiringan → kesan kedalaman.
    final bayangan = BoxShadow(
      color: Colors.black.withValues(alpha: 0.28 * masuk),
      blurRadius: 28,
      spreadRadius: -6,
      offset: Offset(-_miringY * 36, 18 + _miringX * 30),
    );

    final sisi = tampakBelakang
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(math.pi),
            child: _SisiBelakang(profile: widget.profile, miring: _miringY),
          )
        : _SisiDepan(profile: widget.profile, miring: _miringY);

    return Opacity(
      opacity: masuk.clamp(0.0, 1.0),
      child: Transform(
        alignment: Alignment.center,
        transform: transform,
        child: Container(
          width: ukuran.width,
          height: ukuran.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.group),
            boxShadow: [bayangan],
          ),
          // Tepi tipis seperti kaca agar kartu tegas di latar gelap.
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.group),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.group),
            child: sisi,
          ),
        ),
      ),
    );
  }
}

/// Latar gradient kartu + kilau hologram yang bergeser mengikuti kemiringan.
class _LatarKartu extends StatelessWidget {
  const _LatarKartu({required this.miring, required this.child});

  final double miring;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    // Posisi pita kilau: -1 (kiri) .. 1 (kanan).
    final posisi = (miring / 0.38).clamp(-1.0, 1.0);
    final tengah = 0.5 + posisi * 0.45;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.header(b),
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        // Watermark logo kampus.
        Positioned(
          right: -24,
          bottom: -28,
          width: 170,
          child: Image.asset(
            'assets/images/logo_utb.png',
            opacity: const AlwaysStoppedAnimation(0.07),
            color: Colors.white,
            colorBlendMode: BlendMode.srcIn,
          ),
        ),
        child,
        // Kilau hologram.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0),
                  Colors.white.withValues(alpha: 0.14),
                  AppColors.aquaDark.withValues(alpha: 0.12),
                  Colors.white.withValues(alpha: 0),
                ],
                stops: [
                  (tengah - 0.25).clamp(0.0, 1.0),
                  (tengah - 0.04).clamp(0.0, 1.0),
                  (tengah + 0.06).clamp(0.0, 1.0),
                  (tengah + 0.25).clamp(0.0, 1.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SisiDepan extends StatelessWidget {
  const _SisiDepan({required this.profile, required this.miring});

  final Profile profile;
  final double miring;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const putih = Colors.white;
    // 85% → kontras ≥ 4.5:1 di seluruh gradien kartu.
    final putihRedup = Colors.white.withValues(alpha: 0.85);

    return _LatarKartu(
      miring: miring,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: putih,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/images/logo_utb.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Universitas Teknologi Bandung',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(
                          color: putih,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Kartu Tanda Mahasiswa',
                        style: text.labelSmall?.copyWith(color: putihRedup),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _FotoKartu(profile: profile),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(
                          color: putih,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.nim,
                        style: text.bodyLarge?.copyWith(
                          color: putih,
                          letterSpacing: 1.2,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        profile.jurusan,
                        style: text.labelMedium?.copyWith(color: putihRedup),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto persegi panjang 3:4 seperti pas foto di KTM; fallback ke inisial.
class _FotoKartu extends StatelessWidget {
  const _FotoKartu({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inisial = Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        profile.inisial,
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );

    return Container(
      width: 72,
      height: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: switch (profile.foto) {
          null => inisial,
          final path when profile.fotoLogo => Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: Image.asset(
              path,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => inisial,
            ),
          ),
          final path => Image.asset(
            path,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => inisial,
          ),
        },
      ),
    );
  }
}

class _SisiBelakang extends StatelessWidget {
  const _SisiBelakang({required this.profile, required this.miring});

  final Profile profile;
  final double miring;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return _LatarKartu(
      miring: -miring,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          // Strip magnetik.
          Container(height: 24, color: Colors.black.withValues(alpha: 0.75)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      profile.bio,
                      overflow: TextOverflow.fade,
                      style: text.bodySmall?.copyWith(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.92),
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: CustomPaint(
                      painter: _BarcodePainter(profile.nim),
                      size: const Size(double.infinity, 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barcode dekoratif yang deterministik dari digit NIM.
class _BarcodePainter extends CustomPainter {
  _BarcodePainter(this.nim);

  final String nim;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.ink;
    final digit = nim
        .replaceAll(RegExp(r'\D'), '')
        .split('')
        .map(int.parse)
        .toList();
    if (digit.isEmpty) return;

    // Pola batang & celah tipis dari tiap digit (4 elemen per digit),
    // diulang 2x agar rapat seperti barcode sungguhan.
    final pola = <double>[
      for (var r = 0; r < 2; r++)
        for (final d in digit) ...[
          1.0 + d % 2,
          1.0 + (d + r) % 3 * 0.5,
          1.0 + (d * 3) % 4 * 0.5,
          1.0,
        ],
    ];
    final total = pola.fold<double>(0, (a, b) => a + b);
    final skala = size.width / total;

    var x = 0.0;
    for (var i = 0; i < pola.length; i++) {
      final w = pola[i] * skala;
      if (i.isEven) canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.nim != nim;
}
