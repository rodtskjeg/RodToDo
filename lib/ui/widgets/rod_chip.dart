import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

/// Option chip in the quick-add sheet: 36 px visual, 48 px tap height.
class RodChip extends StatelessWidget {
  const RodChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final fg = selected ? c.onAccent : c.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.fromLTRB(10, 6, 16, 6),
            decoration: BoxDecoration(
              color: selected ? c.accent : c.glassStrong,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? c.accent : c.borderField),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: selected ? c.onAccent : c.icon),
                const SizedBox(width: RodSpace.xs),
                Flexible(
                  child: Text(
                    label,
                    style: context.text.labelLarge!.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
