import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';

/// A list, label or built-in view with its number of open tasks. Shows
/// either an [icon] or the colour [dot].
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.name,
    required this.onTap,
    this.count,
    this.icon,
    this.dot,
    this.depth = 0,
    this.favourite = false,
  });

  final String name;
  final VoidCallback onTap;
  final int? count;
  final IconData? icon;
  final Color? dot;
  final int depth;
  final bool favourite;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RodRadius.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 + depth * 28, 8, 12, 8),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: icon != null
                      ? Icon(icon, size: 22, color: c.icon)
                      : Center(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: RodSpace.md),
                Expanded(child: Text(name, style: context.text.titleSmall)),
                if (favourite)
                  Padding(
                    padding: const EdgeInsets.only(left: RodSpace.sm),
                    child: Icon(
                      Icons.star_outline_rounded,
                      size: 18,
                      color: c.icon,
                      semanticLabel: AppLocalizations.of(context).favouriteOn,
                    ),
                  ),
                if (count != null)
                  Padding(
                    padding: const EdgeInsets.only(left: RodSpace.sm),
                    child: Text(
                      '$count',
                      style: context.text.bodyMedium!.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                const SizedBox(width: RodSpace.xs),
                Icon(Icons.chevron_right_rounded, size: 20, color: c.icon),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
