import 'package:material_ui/material_ui.dart';

import '../../domain/organise.dart';
import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';

/// Heading of a section: tap to fold, [menu] for its actions.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.section,
    required this.count,
    required this.onFold,
    required this.menu,
  });

  final Section section;
  final int count;
  final VoidCallback onFold;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            button: true,
            hint: section.folded
                ? l.unfoldSection(section.name)
                : l.foldSection(section.name),
            child: InkWell(
              onTap: onFold,
              borderRadius: BorderRadius.circular(RodRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: section.folded ? -0.25 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: c.icon,
                      ),
                    ),
                    const SizedBox(width: RodSpace.xs),
                    Flexible(
                      child: Text(
                        section.name,
                        style: context.text.labelMedium,
                      ),
                    ),
                    const SizedBox(width: RodSpace.xs),
                    Text(
                      '$count',
                      style: context.text.bodySmall!.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        menu,
      ],
    );
  }
}
