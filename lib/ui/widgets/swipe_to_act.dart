import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

/// What a swipe shows and does.
class Swipe {
  const Swipe({
    required this.icon,
    required this.label,
    required this.onAct,
    this.deletes = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onAct;

  /// The row slides out and is gone.
  final bool deletes;
}

/// Swipe a row to the right or left. The same actions are reachable without
/// gestures (checkbox, long-press menu).
class SwipeToAct extends StatelessWidget {
  const SwipeToAct({
    super.key,
    required this.itemKey,
    required this.right,
    required this.left,
    required this.child,
  });

  final Key itemKey;

  /// Null turns that direction off.
  final Swipe? right, left;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final right = this.right, left = this.left;
    if (right == null && left == null) return child;
    return Dismissible(
      key: itemKey,
      direction: right == null
          ? DismissDirection.endToStart
          : left == null
          ? DismissDirection.startToEnd
          : DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.4,
        DismissDirection.endToStart: 0.4,
      },
      // A second background needs a first one, even when it never shows.
      background: right == null
          ? const SizedBox()
          : _Action(swipe: right, alignment: Alignment.centerLeft),
      secondaryBackground: left == null
          ? null
          : _Action(swipe: left, alignment: Alignment.centerRight),
      confirmDismiss: (direction) async {
        final swipe = direction == DismissDirection.startToEnd ? right! : left!;
        if (swipe.deletes) {
          HapticFeedback.mediumImpact();
          return true;
        }
        HapticFeedback.lightImpact();
        swipe.onAct();
        return false; // The row stays, or moves to its new place.
      },
      onDismissed: (direction) =>
          (direction == DismissDirection.startToEnd ? right! : left!).onAct(),
      child: child,
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.swipe, required this.alignment});

  final Swipe swipe;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final foreground = context.rod.onAccent;
    final children = [
      Icon(swipe.icon, color: foreground, size: 20),
      const SizedBox(width: RodSpace.sm),
      Text(
        swipe.label,
        style: context.text.labelLarge!.copyWith(color: foreground),
      ),
    ];
    return Container(
      decoration: BoxDecoration(
        color: swipe.deletes ? context.rod.danger : context.rod.accent,
        borderRadius: BorderRadius.circular(RodRadius.xl),
      ),
      padding: const EdgeInsets.symmetric(horizontal: RodSpace.xxl),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: alignment == Alignment.centerLeft
            ? children
            : children.reversed.toList(),
      ),
    );
  }
}
