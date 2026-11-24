import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../cubit/profile_cubit.dart';
import '../models/profile.dart';
import '../theme/app_theme.dart';
import '../widgets/aurora_background.dart';
import '../widgets/gradient_widgets.dart';
import '../widgets/hobby_item.dart';
import '../widgets/info_card.dart';
import '../widgets/profile_header.dart';
import '../widgets/section_title.dart';
import '../widgets/skill_item.dart';

/// Halaman utama (satu-satunya halaman) aplikasi.
class ProfilPage extends StatefulWidget {
  const ProfilPage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  /// Lebar minimum untuk layout dua kolom.
  static const double breakpointLebar = 900;

  /// Jumlah skill yang tampil sebelum "Tampilkan semua" di layar sempit.
  static const int batasSkill = 6;

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  /// Kategori skill yang sedang difilter (state lokal → setState).
  String _kategori = Profile.kategoriSemua;

  /// Apakah semua skill ditampilkan (state lokal → setState).
  bool _semuaSkill = false;

  // ---------- Fungsi bantu data ----------

  /// Faktor skala teks dari pengaturan HP (1.0 = normal, 2.0 = 200%).
  double get _skalaTeks => MediaQuery.textScalerOf(context).scale(16) / 16;

  /// NIM dan jurusan sudah tampil di header, jadi kontak cukup email & telepon.
  /// Ketuk baris membuka aplikasinya; tombol di kanan menyalin.
  List<
    ({
      Widget ikon,
      String label,
      String nilai,
      String salin,
      String aksi,
      Uri uri,
    })
  >
  _daftarKontak(Profile p) => [
    (
      ikon: const Icon(Icons.email_rounded),
      label: 'Email',
      nilai: p.email,
      salin: p.email,
      aksi: 'Kirim email',
      uri: Uri(scheme: 'mailto', path: p.email),
    ),
    (
      ikon: const FaIcon(FontAwesomeIcons.whatsapp),
      label: 'WhatsApp',
      nilai: p.teleponFormat,
      salin: p.telepon,
      aksi: 'Chat WhatsApp',
      uri: Uri.https('wa.me', '/${p.teleponWa}'),
    ),
  ];

  void _salin(String label, String nilai) {
    Clipboard.setData(ClipboardData(text: nilai));
    _tampilPesan('$label disalin');
  }

  /// Buka aplikasi kontak; jika aplikasinya tidak ada, salin sebagai gantinya.
  Future<void> _hubungi(Uri uri, String label, String salin) async {
    var terbuka = false;
    try {
      terbuka = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      terbuka = false;
    }
    if (!terbuka && mounted) {
      Clipboard.setData(ClipboardData(text: salin));
      _tampilPesan('Aplikasi $label tidak ditemukan, jadi $label disalin.');
    }
  }

  void _tampilPesan(String pesan, {SnackBarAction? aksi}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan), action: aksi));
  }

  // ---------- Interaksi ----------

  Future<void> _pilihStatus(Profile profile) async {
    final dipilih = await showModalBottomSheet<StatusMahasiswa>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Ubah status', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final s in StatusMahasiswa.values)
              ListTile(
                minTileHeight: 56,
                leading: Icon(
                  s.ikon,
                  color: s.warnaTeks(Theme.of(context).brightness),
                ),
                title: Text(
                  s.label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                trailing: s == profile.status
                    ? Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.pop(context, s),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (dipilih != null && mounted) {
      context.read<ProfileCubit>().ubahStatus(dipilih);
      _tampilPesan('Status diubah ke ${dipilih.label}');
    }
  }

  Future<void> _tambahHobi() async {
    // Controller dimiliki dialog itu sendiri dan dibuang saat dialog benar-benar
    // lepas dari layar (setelah animasi tutup), bukan saat Future selesai.
    final sudahAda = context
        .read<ProfileCubit>()
        .state
        .hobi
        .map((h) => h.nama.toLowerCase())
        .toSet();
    final nama = await showDialog<String>(
      context: context,
      builder: (_) => _DialogTambahHobi(sudahAda: sudahAda),
    );
    if (nama == null || !mounted) return;

    // Dialog sudah memvalidasi; Cubit tetap memeriksa ulang.
    if (context.read<ProfileCubit>().tambahHobi(nama)) {
      _tampilPesan('${nama.trim()} ditambahkan');
    }
  }

  /// Hapus berdasarkan nama dari state terbaru; pemicu ganda aman diabaikan.
  void _hapusHobi(String nama) {
    final cubit = context.read<ProfileCubit>();
    final dihapus = cubit.hapusHobi(nama);
    if (dihapus == null) return; // sudah terhapus oleh pemicu sebelumnya
    HapticFeedback.mediumImpact();
    _tampilPesan(
      '${dihapus.hobi.nama} dihapus',
      aksi: SnackBarAction(
        label: 'Urungkan',
        onPressed: () => cubit.pulihkanHobi(dihapus.index, dihapus.hobi),
      ),
    );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    // Latar, Scaffold, dan AppBar tidak bergantung pada data profil, jadi
    // berada di luar BlocBuilder; hanya isi halaman yang dibangun ulang.
    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Profil Mahasiswa'),
          actions: [
            IconButton(
              tooltip: widget.isDark
                  ? 'Ganti ke mode terang'
                  : 'Ganti ke mode gelap',
              onPressed: widget.onToggleTheme,
              icon: Icon(
                widget.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<ProfileCubit, Profile>(
            builder: (context, profile) {
              // Jika kategori terpilih hilang (mis. data berubah), kembali ke "Semua".
              if (!profile.kategoriSkill.contains(_kategori)) {
                _kategori = Profile.kategoriSemua;
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final lebar =
                      constraints.maxWidth >= ProfilPage.breakpointLebar;
                  final header = ProfileHeader(
                    profile: profile,
                    onStatusTap: () => _pilihStatus(profile),
                  );
                  final konten = [
                    _kontakSection(profile),
                    const SizedBox(height: 28),
                    _hobiSection(profile),
                    const SizedBox(height: 28),
                    _skillSection(
                      profile,
                      tampilkanSemua: lebar || _semuaSkill,
                    ),
                  ];

                  if (lebar) {
                    // Rata atas: konten pendek tidak melayang di tengah layar.
                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 440,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  8,
                                  12,
                                  24,
                                ),
                                child: header,
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  8,
                                  24,
                                  24,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: konten,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [header, const SizedBox(height: 28), ...konten],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _kontakSection(Profile profile) {
    final kontak = _daftarKontak(profile);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(
          judul: 'Kontak',
          keterangan: 'Ketuk untuk menghubungi',
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: kontak.length,
            itemBuilder: (context, i) {
              final k = kontak[i];
              return Column(
                children: [
                  if (i > 0) const Divider(indent: 72),
                  InfoCard(
                    ikon: k.ikon,
                    label: k.label,
                    nilai: k.nilai,
                    aksiLabel: k.aksi,
                    onTap: () => _hubungi(k.uri, k.label, k.salin),
                    onSalin: () => _salin(k.label, k.salin),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _hobiSection(Profile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          judul: 'Hobi',
          keterangan: profile.hobi.isEmpty
              ? 'Belum ada hobi. Ketuk Tambah untuk mengisi.'
              : 'Ketuk hobi untuk menghapus',
        ),
        SizedBox(
          // Tinggi mengikuti skala teks agar label tidak terpotong (WCAG 1.4.4).
          height: 70 + 26 * _skalaTeks,
          // Item terakhir selalu tombol "Tambah", sejajar dengan hobi lain.
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: profile.hobi.length + 1,
            itemBuilder: (context, i) {
              if (i == profile.hobi.length) {
                return _TambahHobiItem(onPressed: _tambahHobi);
              }
              final hobi = profile.hobi[i];
              // Key per nama: hanya hobi yang baru masuk yang beranimasi.
              return _Muncul(
                key: ValueKey(hobi.nama),
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: HobbyItem(
                    hobi: hobi,
                    onHapus: () => _hapusHobi(hobi.nama),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _skillSection(Profile profile, {required bool tampilkanSemua}) {
    final semua = profile.skillBerdasarkanKategori(_kategori);
    final terpotong = !tampilkanSemua && semua.length > ProfilPage.batasSkill;
    final skills = terpotong
        ? semua.take(ProfilPage.batasSkill).toList()
        : semua;
    final bisaDiringkas = _semuaSkill && semua.length > ProfilPage.batasSkill;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(
          judul: 'Skill',
          keterangan: 'Diurutkan dari yang paling dikuasai',
        ),
        // Chip kategori dalam satu baris yang bisa digeser; tepi kanan memudar
        // sebagai tanda masih ada chip lain di luar layar.
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            colors: const [Colors.black, Colors.black, Colors.transparent],
            stops: [0, 1 - 32 / rect.width, 1],
          ).createShader(rect),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 32),
            child: Row(
              spacing: 8,
              children: [
                for (final k in profile.kategoriSkill)
                  ChoiceChip(
                    // Titik warna kategori = warna ikon di kartu skill-nya.
                    avatar: k == Profile.kategoriSemua
                        ? null
                        : _TitikKategori(kategori: k),
                    label: Text(k),
                    selected: k == _kategori,
                    onSelected: (_) => setState(() => _kategori = k),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Ganti kategori → fade-through: grid lama hilang cepat, baru grid baru
        // masuk. Tinggi (termasuk tombol "Tampilkan semua") berubah sekali,
        // halus, mengikuti grid baru — tanpa lompatan scroll.
        AnimatedSize(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          // Kurva standar M3: geseran ±300 dp mulai dari diam, tidak melompat.
          curve: Easing.standard,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.sedang),
                reverseDuration: AppMotion.durasi(
                  context,
                  const Duration(milliseconds: 90),
                ),
                switchInCurve: const Interval(0.3, 1, curve: AppMotion.kurva),
                // Grid lama diposisikan absolut: ukuran mengikuti grid baru saja.
                layoutBuilder: (current, previous) => Stack(
                  // Tanpa klip: baris lama memudar, lalu dipotong oleh AnimatedSize.
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    for (final p in previous)
                      Positioned(top: 0, left: 0, right: 0, child: p),
                    ?current,
                  ],
                ),
                child: GridView.builder(
                  key: ValueKey(_kategori),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  // Jumlah kolom menyesuaikan lebar layar secara otomatis.
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 250,
                    // Tinggi kartu ikut membesar saat teks diperbesar (WCAG 1.4.4).
                    mainAxisExtent: 30 + 92 * _skalaTeks,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: skills.length,
                  itemBuilder: (context, i) => SkillItem(skill: skills[i]),
                ),
              ),
              if (terpotong || bisaDiringkas) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: () => setState(() => _semuaSkill = !_semuaSkill),
                    icon: Icon(
                      terpotong
                          ? Icons.expand_more_rounded
                          : Icons.expand_less_rounded,
                    ),
                    label: Text(
                      terpotong
                          ? 'Tampilkan semua (${semua.length})'
                          : 'Tampilkan lebih sedikit',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Titik kecil berwarna kategori di chip filter.
class _TitikKategori extends StatelessWidget {
  const _TitikKategori({required this.kategori});

  final String kategori;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.kategori(kategori, Theme.of(context).brightness),
        ),
      ),
    );
  }
}

/// Masuk sekali saat pertama dibangun: memudar dan membesar sedikit.
class _Muncul extends StatelessWidget {
  const _Muncul({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, const Duration(milliseconds: 260)),
      curve: AppMotion.kurva,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
      ),
    );
  }
}

/// Item "Tambah" di ujung daftar hobi, sejajar dengan item hobi lain.
class _TambahHobiItem extends StatelessWidget {
  const _TambahHobiItem({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 80,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(5),
            child: GradientIconButton(
              ikon: Icons.add_rounded,
              tooltip: 'Tambah hobi',
              onPressed: onPressed,
            ),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Text(
              'Tambah',
              maxLines: 1,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog "Tambah hobi" yang memiliki dan membuang controller-nya sendiri.
/// Nama divalidasi langsung di dalam dialog, jadi isian tidak hilang.
class _DialogTambahHobi extends StatefulWidget {
  const _DialogTambahHobi({required this.sudahAda});

  /// Nama hobi yang sudah ada (huruf kecil).
  final Set<String> sudahAda;

  @override
  State<_DialogTambahHobi> createState() => _DialogTambahHobiState();
}

class _DialogTambahHobiState extends State<_DialogTambahHobi> {
  final _controller = TextEditingController();

  String get _nama => _controller.text.trim();
  bool get _duplikat => widget.sudahAda.contains(_nama.toLowerCase());
  bool get _valid => _nama.isNotEmpty && !_duplikat;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_valid) Navigator.pop(context, _nama);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah hobi'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: 'Nama hobi',
          hintText: 'Contoh: Bersepeda',
          border: const OutlineInputBorder(),
          errorText: _duplikat ? '$_nama sudah ada di daftar hobi' : null,
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _simpan(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _valid ? _simpan : null,
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}
