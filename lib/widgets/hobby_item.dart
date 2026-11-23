import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/hobi.dart';
import '../theme/app_theme.dart';
import 'focus_ring.dart';

/// Item hobi: ikon di dalam cincin gradien + label.
///
/// Hapus lewat tiga jalur (WCAG 2.1.1 & 4.1.2):
/// - sentuh: tekan lama,
/// - keyboard: fokus lalu tombol Delete / Backspace,
/// - pembaca layar: aksi "Hapus hobi" (atau ketuk dua kali dan tahan).
class HobbyItem extends StatelessWidget {
  const HobbyItem({super.key, required this.hobi, this.onHapus});

  final Hobi hobi;
  final VoidCallback? onHapus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final b = Theme.of(context).brightness;
    final text = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: 'Hobi ${hobi.nama}',
      hint: onHapus == null ? null : 'Tekan lama untuk menghapus',
      onLongPress: onHapus,
      customSemanticsActions: onHapus == null
          ? null
          : {const CustomSemanticsAction(label: 'Hapus hobi'): onHapus!},
      excludeSemantics: true,
      child: CallbackShortcuts(
        bindings: onHapus == null
            ? const {}
            : {
                const SingleActivator(LogicalKeyboardKey.delete): onHapus!,
                const SingleActivator(LogicalKeyboardKey.backspace): onHapus!,
              },
        child: FocusRing(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.item),
          ),
          child: InkWell(
            onLongPress: onHapus,
            borderRadius: BorderRadius.circular(AppRadius.item),
            child: SizedBox(
              width: 80,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Cincin gradien 2.5 px di sekeliling lingkaran ikon.
                  Container(
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(colors: AppColors.ring(b)),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: b == Brightness.dark
                            ? AppColors.surfaceDark
                            : AppColors.surface,
                      ),
                      child: FaIcon(hobi.ikon, size: 21, color: scheme.primary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hobi.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: text.labelLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
