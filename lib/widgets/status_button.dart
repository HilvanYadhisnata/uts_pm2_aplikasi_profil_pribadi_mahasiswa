import 'package:flutter/material.dart';

import '../models/status_mahasiswa.dart';
import '../theme/app_theme.dart';
import 'focus_ring.dart';

/// Tombol status mahasiswa: ikon + label + ▾, area sentuh minimal 48 dp.
class StatusButton extends StatelessWidget {
  const StatusButton({super.key, required this.status, this.onTap});

  final StatusMahasiswa status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Warna teks khusus per mode agar kontras ≥ 4.5:1 di atas tint.
    final warnaTeks = status.warnaTeks(Theme.of(context).brightness);

    // container: node sendiri (tidak tergabung dengan teks sekitar);
    // onTap eksplisit agar pembaca layar bisa mengaktifkannya.
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: 'Status ${status.label}',
      hint: 'Ketuk untuk mengubah status',
      onTap: onTap,
      excludeSemantics: true,
      child: FocusRing(
        // Warna tint & tepi berpindah halus saat status berganti.
        child: AnimatedContainer(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          curve: AppMotion.kurva,
          decoration: ShapeDecoration(
            color: status.warna.withValues(alpha: 0.12),
            shape: StadiumBorder(
              side: BorderSide(color: status.warna.withValues(alpha: 0.45)),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: AnimatedSwitcher(
                    duration: AppMotion.durasi(context, AppMotion.cepat),
                    child: Row(
                      key: ValueKey(status),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(status.ikon, size: 18, color: warnaTeks),
                        const SizedBox(width: 8),
                        Text(
                          status.label,
                          style: text.labelLarge?.copyWith(
                            color: warnaTeks,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.expand_more_rounded,
                          size: 20,
                          color: warnaTeks,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
