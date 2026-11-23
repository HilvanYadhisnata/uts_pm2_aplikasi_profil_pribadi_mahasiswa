import 'package:flutter/material.dart';

import 'gradient_widgets.dart';

/// Judul tiap bagian (Kontak, Hobi, Skill) dengan keterangan dan aksi opsional.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.judul,
    required this.ikon,
    this.keterangan,
    this.aksi,
  });

  final String judul;
  final IconData ikon;
  final String? keterangan;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          GradientIconTile(ikon: ikon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(judul, style: text.titleMedium),
                ),
                if (keterangan != null)
                  Text(keterangan!, style: text.bodySmall),
              ],
            ),
          ),
          ?aksi,
        ],
      ),
    );
  }
}
