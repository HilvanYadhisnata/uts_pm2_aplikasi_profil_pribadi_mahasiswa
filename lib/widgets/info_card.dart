import 'package:flutter/material.dart';

/// Satu baris kontak (ListTile) di dalam kartu kontak. Ketuk untuk menyalin.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
    this.onTap,
  });

  final IconData ikon;
  final String label;
  final String nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListTile(
      onTap: onTap,
      minTileHeight: 64,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.10),
          shape: BoxShape.circle,
        ),
        child: Icon(ikon, color: scheme.primary, size: 20),
      ),
      title: Text(label, style: text.labelMedium),
      subtitle: Text(
        nilai,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.bodyLarge,
      ),
      trailing: onTap == null
          ? null
          : Tooltip(
              message: 'Salin $label',
              child: Icon(
                Icons.copy_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
    );
  }
}
