import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Latar berkabut: beberapa cahaya radial lembut di atas warna dasar.
/// Statis dan tanpa blur (BackdropFilter), jadi ringan di HP.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _AuroraPainter(b))),
        child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.brightness);

  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final gelap = brightness == Brightness.dark;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = gelap ? AppColors.backgroundDark : AppColors.background,
    );

    final w = size.width;
    final h = size.height;
    final r = w < h ? w : h;

    // (posisi relatif, radius relatif, warna, alpha terang, alpha gelap)
    final cahaya = <(Offset, double, Color, double, double)>[
      (Offset(w * 0.05, h * 0.02), r * 0.95, AppColors.blue, 0.12, 0.30),
      (Offset(w * 0.98, h * 0.16), r * 0.80, AppColors.teal, 0.10, 0.20),
      (Offset(w * 0.08, h * 0.58), r * 0.70, AppColors.aqua, 0.10, 0.08),
      (Offset(w * 0.95, h * 0.88), r * 0.95, AppColors.blue, 0.08, 0.22),
    ];

    for (final (pusat, radius, warna, aTerang, aGelap) in cahaya) {
      final alpha = gelap ? aGelap : aTerang;
      canvas.drawCircle(
        pusat,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              warna.withValues(alpha: alpha),
              warna.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: pusat, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.brightness != brightness;
}
