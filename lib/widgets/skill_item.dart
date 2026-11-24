import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/skill.dart';
import '../theme/app_theme.dart';
import 'gradient_widgets.dart';

/// Kartu satu skill: ikon + nama, bar level, dan predikat.
class SkillItem extends StatelessWidget {
  const SkillItem({super.key, required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Semantics(
      label: '${skill.nama}, ${skill.predikat}, level ${skill.level} persen',
      excludeSemantics: true,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.item),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FaIcon(skill.ikon, size: 17, color: scheme.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      skill.nama,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(height: 1.2),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientBar(nilai: skill.persen),
                  const SizedBox(height: 6),
                  // Predikat + angka level: angka membedakan skill yang
                  // predikatnya sama.
                  Row(
                    children: [
                      Expanded(
                        child: Text(skill.predikat, style: text.labelSmall),
                      ),
                      Text(
                        '${skill.level}',
                        style: text.labelSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
