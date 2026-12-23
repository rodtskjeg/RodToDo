import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/view_options.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../settings/settings_controller.dart';
import '../theme/rod_colors.dart';
import '../widgets/rod_chip.dart';
import '../widgets/rod_sheet.dart';
import 'pickers.dart';

/// Button that opens the sorting, grouping and layout of the screen [viewKey].
class ViewOptionsButton extends StatelessWidget {
  const ViewOptionsButton({
    super.key,
    required this.viewKey,
    this.board = false,
  });

  final String viewKey;

  /// Whether this screen can show columns.
  final bool board;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).viewOptions,
    icon: Icon(Icons.tune_rounded, color: context.rod.icon),
    onPressed: () => showRodSheet<void>(
      context,
      title: AppLocalizations.of(context).viewOptions,
      builder: (_) => _Options(viewKey: viewKey, board: board),
    ),
  );
}

class _Options extends StatelessWidget {
  const _Options({required this.viewKey, required this.board});

  final String viewKey;
  final bool board;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = context.watch<SettingsController>();
    final now = settings.viewOf(viewKey);
    void set(ViewOptions v) => settings.setView(viewKey, v);

    Widget choices<T>(
      String title,
      Map<T, String> names,
      T selected,
      ValueChanged<T> onPick,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(title),
        Wrap(
          spacing: RodSpace.sm,
          children: [
            for (final MapEntry(key: value, value: name) in names.entries)
              RodChip(
                label: name,
                selected: value == selected,
                onTap: () => onPick(value),
              ),
          ],
        ),
        const SizedBox(height: RodSpace.md),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (board)
          choices(
            l.layoutLabel,
            {false: l.layoutList, true: l.layoutBoard},
            now.board,
            (v) => set(now.copyWith(board: v)),
          ),
        choices(
          l.sortLabel,
          {
            TaskSort.manual: l.sortManual,
            TaskSort.date: l.sortDate,
            TaskSort.priority: l.priorityLabel,
            TaskSort.name: l.sortName,
            TaskSort.created: l.sortCreated,
          },
          now.sort,
          (v) => set(now.copyWith(sort: v)),
        ),
        choices(
          l.groupLabel,
          {
            TaskGrouping.none: l.groupNone,
            TaskGrouping.date: l.sortDate,
            TaskGrouping.priority: l.priorityLabel,
            TaskGrouping.label: l.labelsTitle,
          },
          now.group,
          (v) => set(now.copyWith(group: v)),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.doneAction),
        ),
      ],
    );
  }
}

/// Heading of a group made by [grouping].
String groupTitle(
  BuildContext context,
  TaskGroup group,
  TaskGrouping grouping,
  DateTime today,
) {
  final l = AppLocalizations.of(context);
  return switch (grouping) {
    TaskGrouping.none => '',
    TaskGrouping.date =>
      group.overdue
          ? l.overdue
          : group.day == null
          ? l.noDate
          : dayLabel(context, group.day!, today),
    TaskGrouping.priority => priorityName(l, group.priority!),
    TaskGrouping.label => group.label.isEmpty ? l.noLabel : group.label,
  };
}
