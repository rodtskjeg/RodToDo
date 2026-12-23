import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import '../widgets/options_sheet.dart';
import 'task_list_view_model.dart';

String priorityName(AppLocalizations l, Priority p) => switch (p) {
  Priority.none => l.priorityNone,
  Priority.low => l.priorityLow,
  Priority.medium => l.priorityMedium,
  Priority.high => l.highPriority,
};

/// Returns null when dismissed.
Future<Priority?> pickPriority(BuildContext context, Priority? current) async {
  final l = AppLocalizations.of(context);
  final choice = await showOptionsSheet<Priority>(
    context,
    title: l.priorityLabel,
    selected: current,
    options: [
      for (final p in Priority.values.reversed)
        Option(p, priorityName(l, p), icon: Icons.flag_outlined),
    ],
  );
  return choice?.value;
}

/// Asks for a list; id null means Inbox. `changed` is false when the user
/// dismissed the sheet or kept the current list. Without [showCurrent] every
/// choice counts as a change, for tasks from different lists.
Future<({bool changed, int? id})> pickList(
  BuildContext context,
  int? current, {
  bool showCurrent = true,
}) async {
  final l = AppLocalizations.of(context);
  final vm = context.read<TaskListViewModel>();
  // 0 stands for the Inbox; stored ids start at 1.
  final choice = await showOptionsSheet<int>(
    context,
    title: l.menuMoveToList,
    selected: showCurrent ? current ?? 0 : null,
    options: [
      Option(0, l.inbox, icon: Icons.inbox_outlined),
      for (final (:list, :depth) in vm.listTree)
        Option(
          list.id,
          list.name,
          dot: context.listColor(list.color),
          depth: depth,
        ),
    ],
  );
  if (choice == null) return (changed: false, id: current);
  final id = choice.value == 0 ? null : choice.value;
  return (changed: !showCurrent || id != current, id: id);
}

/// Asks for a section of [listId]; id null means none.
Future<({bool changed, int? id})> pickSection(
  BuildContext context,
  int listId,
  int? current,
) async {
  final l = AppLocalizations.of(context);
  final vm = context.read<TaskListViewModel>();
  final choice = await showOptionsSheet<int>(
    context,
    title: l.sectionLabel,
    selected: current ?? 0,
    options: [
      Option(0, l.noSection),
      for (final s in vm.sectionsOf(listId)) Option(s.id, s.name),
    ],
  );
  if (choice == null) return (changed: false, id: current);
  final id = choice.value == 0 ? null : choice.value;
  return (changed: id != current, id: id);
}
