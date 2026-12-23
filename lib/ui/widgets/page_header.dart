import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';

/// Large page title with a subtitle and an optional progress bar.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.progress,
    this.action,
  });

  final String title;
  final String subtitle;

  /// Done and total; hidden when the total is 0.
  final (int, int)? progress;

  /// Button beside the title.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final (done, total) = progress ?? (0, 0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.text.displaySmall),
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
          ),
          if (total > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: done / total,
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: RodSpace.md),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.5,
                  ),
                  child: Text(
                    AppLocalizations.of(context).progressLabel(done, total),
                    style: context.text.labelMedium!.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Small capital heading above a group, with an optional button.
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, RodSpace.sm, 0, RodSpace.xs),
    // Wraps, so a long button moves below the heading at large text sizes.
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(
              text.toUpperCase(),
              style: context.text.labelSmall!.copyWith(
                color: context.rod.textSecondary,
              ),
            ),
          ),
          // Accent text is too pale on the glow (4.3:1): use the text colour.
          if (trailing != null)
            TextButtonTheme(
              data: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: context.rod.textPrimary,
                  minimumSize: const Size(48, 48),
                  textStyle: context.text.labelLarge,
                ),
              ),
              child: trailing!,
            ),
        ],
      ),
    ),
  );
}
