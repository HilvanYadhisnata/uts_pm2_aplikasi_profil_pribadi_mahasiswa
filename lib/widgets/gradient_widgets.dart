import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'focus_ring.dart';

/// Kotak ikon berisi gradien merek dengan ikon putih.
class GradientIconTile extends StatelessWidget {
  const GradientIconTile({super.key, required this.ikon, this.size = 32});

  final IconData ikon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient(Theme.of(context).brightness),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(ikon, size: size * 0.56, color: Colors.white),
    );
  }
}

/// Tombol ikon bulat bergradien (mis. tombol tambah hobi).
class GradientIconButton extends StatelessWidget {
  const GradientIconButton({
    super.key,
    required this.ikon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData ikon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    // Semantics di lapisan terluar: satu node tombol utuh untuk pembaca layar
    // (Tooltip tetap tampil visual, tapi tidak membuat node terpisah).
    return Semantics(
      container: true,
      button: true,
      label: tooltip,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        // Bayangan & gradien di Container; Material bulat + clip agar ripple
        // dan area sentuh tidak berbentuk kotak.
        child: FocusRing(
          shape: const CircleBorder(),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient(b),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: Icon(ikon, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bar level bergradien (pengganti LinearProgressIndicator).
class GradientBar extends StatelessWidget {
  const GradientBar({super.key, required this.nilai, this.tinggi = 6});

  /// 0.0 – 1.0
  final double nilai;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: tinggi,
        color: scheme.primary.withValues(alpha: 0.12),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: nilai.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.brand(Theme.of(context).brightness),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Teks dengan isian gradien merek (dipakai hemat: angka statistik).
class GradientText extends StatelessWidget {
  const GradientText(this.teks, {super.key, this.style});

  final String teks;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => AppColors.brandGradient(b).createShader(rect),
      child: Text(teks, style: style),
    );
  }
}
