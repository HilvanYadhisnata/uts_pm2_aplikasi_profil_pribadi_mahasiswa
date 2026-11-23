import 'package:flutter/material.dart';

import 'gradient_widgets.dart';

/// Satu angka ringkasan (mis. "12 Skill"), angkanya bergradien.
class StatItem extends StatelessWidget {
  const StatItem({super.key, required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // Tanpa Expanded: tata letak (lebar) ditentukan oleh pemanggil.
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GradientText(nilai, style: text.headlineSmall),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: text.labelMedium),
      ],
    );
  }
}
