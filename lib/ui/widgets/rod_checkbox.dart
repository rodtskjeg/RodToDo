import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

/// Round complete toggle: 22 px visual, 44 px tap target. Done adds a
/// check mark, so state never depends on colour alone.
class RodCheckbox extends StatelessWidget {
  const RodCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final VoidCallback onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    return Semantics(
      label: semanticLabel,
      checked: value,
      button: true,
      excludeSemantics: true,
      onTap: onChanged,
      child: InkResponse(
        onTap: onChanged,
        radius: 22,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value ? c.accent : Colors.transparent,
                border: value ? null : Border.all(color: c.ring, width: 2),
              ),
              child:
                  value
                      ? Icon(Icons.check_rounded, size: 15, color: c.onAccent)
                      : null,
            ),
          ),
        ),
      ),
    );
  }
}
