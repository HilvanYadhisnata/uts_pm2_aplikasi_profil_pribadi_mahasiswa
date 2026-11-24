import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Judul tiap bagian (Kontak, Hobi, Skill): judul besar, keterangan tenang,
/// lalu garis tipis bergradien merek — bahasa yang sama dengan tepi KTM.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.judul, this.keterangan});

  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final warna = AppColors.brand(Theme.of(context).brightness);

    return Padding(
      // Lebih lega di atas judul daripada di bawahnya.
      padding: const EdgeInsets.only(top: 8, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            // 20/700: tegas tapi tidak berat (24/800 terasa kasar).
            child: Text(
              judul,
              style: text.headlineSmall?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (keterangan != null) ...[
            const SizedBox(height: 2),
            Text(keterangan!, style: text.bodySmall),
          ],
          const SizedBox(height: 10),
          // Garis merek tipis: biru baja → teal, memudar lebih cepat.
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  warna[0].withValues(alpha: 0.6),
                  warna[1].withValues(alpha: 0.4),
                  warna[1].withValues(alpha: 0),
                ],
                stops: const [0, 0.3, 0.75],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
