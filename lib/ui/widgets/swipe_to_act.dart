import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';

/// Swipe right to complete (or reopen), swipe left to delete. The same
/// actions are reachable without gestures (checkbox, long-press menu).
class SwipeToAct extends StatelessWidget {
  const SwipeToAct({
    super.key,
    required this.itemKey,
    required this.done,
    required this.onToggle,
    required this.onDelete,
    required this.child,
  });

  final Key itemKey;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return Dismissible(
      key: itemKey,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.4,
        DismissDirection.endToStart: 0.4,
      },
      background: _Action(
        color: c.accent,
        foreground: c.onAccent,
        icon: done ? Icons.undo_rounded : Icons.check_rounded,
        label: done ? l.swipeReopen : l.swipeComplete,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _Action(
        color: c.danger,
        foreground: c.onAccent,
        icon: Icons.delete_outline_rounded,
        label: l.swipeDelete,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          HapticFeedback.lightImpact();
          onToggle();
          return false; // The row stays; it moves to its new section.
        }
        HapticFeedback.mediumImpact();
        return true;
      },
      onDismissed: (_) => onDelete(),
      child: child,
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final Color color, foreground;
  final IconData icon;
  final String label;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final children = [
      Icon(icon, color: foreground, size: 20),
      const SizedBox(width: RodSpace.sm),
      Text(label, style: context.text.labelLarge!.copyWith(color: foreground)),
    ];
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(RodRadius.xl),
      ),
      padding: const EdgeInsets.symmetric(horizontal: RodSpace.xxl),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children:
            alignment == Alignment.centerLeft
                ? children
                : children.reversed.toList(),
      ),
    );
  }
}
