import 'package:flutter/material.dart';

/// Satu angka ringkasan: angka (digit selebar sama, seperti NIM di KTM)
/// di atas label kecil, rata tengah dalam kolomnya.
class StatItem extends StatelessWidget {
  const StatItem({super.key, required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            nilai,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(label, textAlign: TextAlign.center, style: text.labelSmall),
        ],
      ),
    );
  }
}
