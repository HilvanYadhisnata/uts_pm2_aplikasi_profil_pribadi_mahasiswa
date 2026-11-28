import 'package:flutter/material.dart';

/// Satu baris kontak (ListTile) di dalam kartu kontak.
///
/// Ketuk baris → [onTap] (membuka aplikasi email / WhatsApp).
/// Tombol salin di kanan → [onSalin], area sentuh 48 dp.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
    this.aksiLabel,
    this.onTap,
    this.onSalin,
  });

  /// Ikon (Icon atau FaIcon); warna dan ukuran diatur di sini lewat IconTheme.
  final Widget ikon;
  final String label;
  final String nilai;

  /// Nama aksi ketuk untuk pembaca layar, mis. "Kirim email".
  final String? aksiLabel;
  final VoidCallback? onTap;
  final VoidCallback? onSalin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListTile(
      onTap: onTap,
      minTileHeight: 64,
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.10),
          shape: BoxShape.circle,
        ),
        child: IconTheme(
          data: IconThemeData(color: scheme.primary, size: 20),
          child: ikon,
        ),
      ),
      // Label + nilai dalam satu kolom sebagai title: ListTile memusatkannya
      // vertikal (mode subtitle memakai baseline tetap, teks jadi turun).
      title: Semantics(
        hint: aksiLabel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.labelMedium),
            Text(
              // Spasi lebar-nol setelah @: email panjang patah di situ, bukan di tengah kata.
              nilai.replaceAll('@', '@​'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              // Angka lebar sama (seperti NIM di KTM): nomor HP tampak rata.
              style: text.bodyLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
      trailing: onSalin == null
          ? null
          : IconButton(
              tooltip: 'Salin $label',
              onPressed: onSalin,
              icon: Icon(
                Icons.copy_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
    );
  }
}
