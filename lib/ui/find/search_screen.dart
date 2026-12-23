import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../domain/task_query.dart';
import '../../l10n/app_localizations.dart';
import '../settings/settings_controller.dart';
import '../tasks/pickers.dart';
import '../tasks/task_actions.dart';
import '../tasks/task_list_view_model.dart';
import '../tasks/view_options_sheet.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/menu_item.dart';
import '../widgets/options_sheet.dart';
import '../widgets/page_header.dart';
import '../widgets/rod_chip.dart';
import '../widgets/rod_sheet.dart';
import '../widgets/status_views.dart';

enum _FilterAction { rename, delete }

/// Search, or a saved filter when [filterId] is set.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.filterId});

  final int? filterId;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TaskActions<SearchScreen> {
  late int? _filterId = widget.filterId;
  late TaskQuery _query = _filter?.query ?? const TaskQuery();
  late final _text = TextEditingController(text: _query.text);

  SavedFilter? get _filter =>
      _filterId == null ? null : vm.filterById(_filterId!);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(TaskQuery q) {
    if (mounted) setState(() => _query = q);
  }

  Future<void> _pickDue() async {
    // Null cannot be told apart from "nothing chosen", so "any" is -1.
    final choice = await showOptionsSheet<int>(
      context,
      title: l10n.dueDateLabel,
      selected: _query.due?.index ?? -1,
      options: [
        Option(-1, l10n.anyDate),
        for (final d in DueFilter.values) Option(d.index, _dueName(l10n, d)),
      ],
    );
    if (choice == null) return;
    final i = choice.value;
    _set(_query.copyWith(due: () => i < 0 ? null : DueFilter.values[i]));
  }

  Future<void> _save() async {
    final filter = _filter;
    if (filter != null) {
      if (await vm.saveFilter(filter.copyWith(query: _query)) && mounted) {
        snack(l10n.filterSaved(filter.name));
      }
      return;
    }
    final name = await showNameSheet(context, title: l10n.saveFilter);
    if (name == null) return;
    final created = await vm.createFilter(name, _query);
    if (created == null || !mounted) return;
    setState(() => _filterId = created.id);
    snack(l10n.filterSaved(created.name));
  }

  Future<void> _onAction(_FilterAction action, SavedFilter filter) async {
    switch (action) {
      case _FilterAction.rename:
        final name = await showNameSheet(
          context,
          title: l10n.renameFilter,
          initial: filter.name,
        );
        if (name != null) await vm.saveFilter(filter.copyWith(name: name));
      case _FilterAction.delete:
        final undo = await vm.deleteFilter(filter);
        if (undo == null || !mounted) return;
        snack(l10n.deletedNamed(filter.name), undo: () => vm.undo(undo));
        Navigator.of(context).pop();
    }
  }

  Widget _chip<T>({
    required IconData icon,
    required String label,
    required Set<T> selected,
    required Map<T, String> names,
    required ValueChanged<Set<T>> onChanged,
  }) => RodChip(
    icon: icon,
    label: selected.isEmpty
        ? label
        : [
            for (final MapEntry(key: value, value: name) in names.entries)
              if (selected.contains(value)) name,
          ].join(', '),
    selected: selected.isNotEmpty,
    onTap: () => showMultiPicker<T>(
      context,
      title: label,
      options: names,
      selected: selected,
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final filter = _filter;
    // Just deleted; the screen is about to close.
    if (_filterId != null && filter == null) return const Scaffold();

    final viewKey = filter == null ? 'search' : 'filter-${filter.id}';
    final view = context.watch<SettingsController>().viewOf(viewKey);
    final title = filter?.name ?? l10n.searchTitle;
    final found = _query.isEmpty ? const <Task>[] : vm.search(_query);
    final changed = !_query.isEmpty && _query != filter?.query;

    return DetailScaffold(
      title: title,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ViewOptionsButton(viewKey: viewKey),
          if (filter != null)
            PopupMenuButton<_FilterAction>(
              tooltip: l10n.filterActions,
              icon: Icon(Icons.more_vert_rounded, color: context.rod.icon),
              onSelected: (a) => _onAction(a, filter),
              itemBuilder: (context) => [
                rodMenuItem(
                  context,
                  _FilterAction.rename,
                  Icons.edit_outlined,
                  l10n.renameFilter,
                ),
                rodMenuItem(
                  context,
                  _FilterAction.delete,
                  Icons.delete_outline_rounded,
                  l10n.deleteFilter,
                  danger: true,
                ),
              ],
            ),
        ],
      ),
      bottom: selectionBar(),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FieldLabel(l10n.searchLabel),
              TextField(
                controller: _text,
                autofocus: filter == null && widget.filterId == null,
                textInputAction: TextInputAction.search,
                onChanged: (t) => _set(_query.copyWith(text: t.trim())),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: context.rod.icon,
                  ),
                  suffixIcon: _text.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clearText,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _text.clear();
                            _set(_query.copyWith(text: ''));
                          },
                        ),
                ),
              ),
              const SizedBox(height: RodSpace.sm),
              Wrap(
                spacing: RodSpace.sm,
                children: [
                  RodChip(
                    icon: Icons.event_outlined,
                    label: _query.due == null
                        ? l10n.dueDateLabel
                        : _dueName(l10n, _query.due!),
                    selected: _query.due != null,
                    onTap: _pickDue,
                  ),
                  _chip<Priority>(
                    icon: Icons.flag_outlined,
                    label: l10n.priorityLabel,
                    selected: _query.priorities,
                    names: {
                      for (final p in Priority.values.reversed)
                        p: priorityName(l10n, p),
                    },
                    onChanged: (v) => _set(_query.copyWith(priorities: v)),
                  ),
                  _chip<int>(
                    icon: Icons.format_list_bulleted_rounded,
                    label: l10n.listsTitle,
                    selected: _query.listIds,
                    names: {
                      TaskQuery.inbox: l10n.inbox,
                      for (final n in vm.listTree) n.list.id: n.list.name,
                    },
                    onChanged: (v) => _set(_query.copyWith(listIds: v)),
                  ),
                  if (vm.labels.isNotEmpty)
                    _chip<int>(
                      icon: Icons.sell_outlined,
                      label: l10n.labelsTitle,
                      selected: _query.labelIds,
                      names: {for (final x in vm.labels) x.id: x.name},
                      onChanged: (v) => _set(_query.copyWith(labelIds: v)),
                    ),
                  RodChip(
                    icon: Icons.check_circle_outline_rounded,
                    label: l10n.completedLabel,
                    selected: _query.done,
                    onTap: () => _set(_query.copyWith(done: !_query.done)),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_query.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search_rounded,
              title: l10n.searchHintTitle,
              body: l10n.searchHintBody,
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Semantics(
              liveRegion: true,
              child: Overline(
                l10n.taskCount(found.length),
                trailing: changed
                    ? TextButton(
                        onPressed: _save,
                        child: Text(
                          filter == null ? l10n.saveFilter : l10n.saveChanges,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          if (found.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.nothingFoundTitle,
                body: l10n.nothingFoundBody,
              ),
            ),
          ...groupSlivers(found, view),
        ],
      ],
    );
  }
}

String _dueName(AppLocalizations l, DueFilter d) => switch (d) {
  DueFilter.overdue => l.overdue,
  DueFilter.today => l.dueToday,
  DueFilter.week => l.next7Days,
  DueFilter.none => l.noDate,
};
