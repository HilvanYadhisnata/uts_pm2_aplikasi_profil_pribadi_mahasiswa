import 'package:flutter/material.dart';

/// Satu angka ringkasan sebaris, mis. "12 skill".
/// Sengaja tenang: angka tebal + label redup, tanpa gradien.
class StatItem extends StatelessWidget {
  const StatItem({super.key, required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            nilai,
            style: text.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 4),
          // Flexible: label boleh turun baris saat teks diperbesar (WCAG 1.4.4).
          Flexible(child: Text(label, style: text.labelMedium)),
        ],
      ),
    );
  }
}
