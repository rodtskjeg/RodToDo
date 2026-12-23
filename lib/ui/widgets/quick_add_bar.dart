import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import 'glass.dart';

/// Bottom entry point for new tasks. Tapping anywhere opens the sheet.
class QuickAddBar extends StatelessWidget {
  const QuickAddBar({super.key, required this.onTap, this.hint});

  final VoidCallback onTap;

  /// Replaces "Add a task…", for example inside a list.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.addTaskAction,
      excludeSemantics: true,
      child: Glass(
        level: GlassLevel.strong,
        blur: true,
        radius: RodRadius.xxxl,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(RodRadius.xxxl),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(RodSpace.xl, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hint ?? l.addTaskPlaceholder,
                      style: context.text.bodyLarge!.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: BorderRadius.circular(RodRadius.xl),
                    ),
                    child: Icon(Icons.add_rounded, color: c.onAccent, size: 26),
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
