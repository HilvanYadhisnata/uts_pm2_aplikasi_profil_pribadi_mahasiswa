import 'package:flutter/material.dart';

import '../models/profile.dart';
import 'ktm_card.dart';
import 'stat_item.dart';
import 'status_button.dart';

/// Header profil: KTM 3D interaktif, lalu status akademik dan ringkasan angka.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile, this.onStatusTap});

  final Profile profile;
  final VoidCallback? onStatusTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ruang ekstra agar kartu yang miring tidak terpotong.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: KtmCard(profile: profile),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.touch_app_rounded,
              size: 16,
              color: text.bodySmall?.color,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Ketuk untuk membalik, geser untuk memiringkan',
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Status akademik', style: text.titleSmall),
                    ),
                    StatusButton(status: profile.status, onTap: onStatusTap),
                  ],
                ),
              ),
              // Ringkasan angka (F2) sebagai pita bawah kartu: tint biru tipis
              // memisahkannya dari baris status tanpa garis atau kartu baru.
              ColoredBox(
                color: scheme.primary.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.08 : 0.05,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StatItem(
                          nilai: '${profile.skill.length}',
                          label: 'skill',
                        ),
                      ),
                      Expanded(
                        child: StatItem(
                          nilai: '${profile.hobi.length}',
                          label: 'hobi',
                        ),
                      ),
                      Expanded(
                        child: StatItem(
                          nilai: '${profile.rataRataSkill.round()}%',
                          label: 'rata-rata level',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
