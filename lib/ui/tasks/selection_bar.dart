import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import '../widgets/glass.dart';

/// Replaces the quick-add bar while tasks are selected. The system's back
/// gesture ends the selection first.
class SelectionBar extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.count,
    required this.onClose,
    required this.actions,
  });

  final int count;
  final VoidCallback onClose;

  /// Icon, name and action of every button.
  final List<(IconData, String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: Glass(
        level: GlassLevel.strong,
        blur: true,
        radius: RodRadius.xxxl,
        padding: const EdgeInsets.all(8),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: RodSpace.md),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        l.selectedCount(count),
                        style: context.text.titleSmall,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l.endSelection,
                    onPressed: onClose,
                    icon: Icon(Icons.close_rounded, color: c.icon),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final (icon, name, action) in actions)
                    IconButton(
                      tooltip: name,
                      onPressed: count == 0 ? null : action,
                      icon: Icon(icon),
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
