import 'package:flutter/material.dart';

/// Cincin fokus yang jelas saat elemen di dalamnya difokus lewat keyboard
/// (WCAG 2.4.7). Tidak tampil saat interaksi sentuh.
class FocusRing extends StatefulWidget {
  const FocusRing({
    super.key,
    required this.child,
    this.shape = const StadiumBorder(),
  });

  final Widget child;
  final ShapeBorder shape;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _fokus = false;

  @override
  void initState() {
    super.initState();
    // Perbarui saat pengguna beralih antara keyboard dan sentuhan, agar cincin
    // tidak tertinggal setelah kembali ke sentuhan tanpa perpindahan fokus.
    FocusManager.instance.addHighlightModeListener(_modeBerubah);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_modeBerubah);
    super.dispose();
  }

  void _modeBerubah(FocusHighlightMode _) {
    if (mounted && _fokus) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) => setState(() => _fokus = f),
      child: CustomPaint(
        foregroundPainter: _fokus && keyboard
            ? _RingPainter(widget.shape, scheme.primary)
            : null,
        child: widget.child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.shape, this.color);

  final ShapeBorder shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Cincin 3 px di luar elemen, dengan celah 2 px.
    final rect = (Offset.zero & size).inflate(4);
    canvas.drawPath(
      shape.getOuterPath(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.shape != shape;
}
