import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';
import 'glass.dart';

/// Floating glass bar for sub-screens: back, title, optional action.
class DetailBar extends StatelessWidget {
  const DetailBar({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Glass(
      blur: true,
      radius: RodRadius.xxl,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          const BackButton(),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.titleMedium),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Glass card that groups rows (settings, task details).
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Glass(
    radius: RodRadius.xxl,
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(children: children),
  );
}

/// Row with icon, label, value and chevron; 56 px high.
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.valueColor,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Color? valueColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RodRadius.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
            child: Row(
              children: [
                Icon(icon, size: 22, color: c.icon),
                const SizedBox(width: RodSpace.md),
                Expanded(child: Text(label, style: context.text.titleSmall)),
                if (value != null)
                  // Not Flexible: a loose flex child would leave its unused
                  // share empty instead of pushing the value to the edge.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                    ),
                    child: Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: context.text.bodyMedium!.copyWith(
                        color: valueColor ?? c.textSecondary,
                      ),
                    ),
                  ),
                trailing ??
                    (onTap == null
                        ? const SizedBox(width: 8)
                        : Icon(
                            Icons.chevron_right_rounded,
                            color: c.icon,
                            size: 20,
                          )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
