import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';
import 'glass.dart';

/// Segmented control for Today / Upcoming / All.
class ViewSwitcher<T> extends StatelessWidget {
  const ViewSwitcher({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    // Segment labels share a fixed width, so they stop growing at 150%
    // (like native segmented controls); "Upcoming" stays one word at 200%.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Glass(
        level: GlassLevel.muted,
        radius: RodRadius.lg,
        padding: const EdgeInsets.all(RodSpace.xxs),
        child: Row(
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Semantics(
                  selected: values[i] == selected,
                  button: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(RodRadius.md),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(values[i]);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        constraints: const BoxConstraints(minHeight: 48),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: values[i] == selected
                              ? c.selected
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(RodRadius.md),
                        ),
                        child: Text(
                          labels[i],
                          textAlign: TextAlign.center,
                          style: context.text.labelLarge!.copyWith(
                            color: values[i] == selected
                                ? c.textPrimary
                                : c.textSecondary,
                            fontWeight: values[i] == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
