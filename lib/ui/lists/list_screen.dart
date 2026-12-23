import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../domain/organise.dart';
import '../../domain/task.dart';
import '../tasks/quick_add_sheet.dart';
import '../tasks/task_actions.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/menu_item.dart';
import '../widgets/page_header.dart';
import '../widgets/rod_sheet.dart';
import '../widgets/section_header.dart';
import '../widgets/status_views.dart';
import 'list_editor_sheet.dart';

enum _ListAction { edit, addSection, favourite, duplicate, archive, delete }

enum _SectionAction { addTask, rename, moveUp, moveDown, delete }

enum _DeleteChoice { delete, archive }

/// One list with its sections. [listId] null shows the Inbox.
class ListScreen extends StatefulWidget {
  const ListScreen({super.key, required this.listId});

  final int? listId;

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> with TaskActions<ListScreen> {
  void _add({int? sectionId}) => showQuickAddSheet(
    context,
    date: null,
    listId: widget.listId,
    sectionId: sectionId,
  );

  // ---- list actions ------------------------------------------------------

  Future<void> _onListAction(_ListAction action, TaskList list) async {
    switch (action) {
      case _ListAction.edit:
        await showListEditor(context, list: list);
      case _ListAction.addSection:
        await _addSection();
      case _ListAction.favourite:
        await vm.saveList(list.copyWith(favourite: !list.favourite));
      case _ListAction.duplicate:
        final copy = await vm.duplicateList(list, l10n.copyName(list.name));
        if (copy != null && mounted) snack(l10n.duplicated(list.name));
      case _ListAction.archive:
        if (list.archived) {
          final undo = await vm.restoreList(list);
          if (undo != null && mounted) snack(l10n.restored(list.name));
        } else {
          await _archive(list);
        }
      case _ListAction.delete:
        await _deleteList(list);
    }
  }

  Future<void> _archive(TaskList list) async {
    final undo = await vm.archiveList(list);
    if (undo == null || !mounted) return;
    snack(l10n.archived(list.name), undo: () => vm.undo(undo));
    Navigator.of(context).pop();
  }

  Future<void> _deleteList(TaskList list) async {
    final inside = vm.contentsOf(list);
    final choice = await _confirmDelete(
      list.name,
      l10n.deleteListBody(
        l10n.sectionCount(inside.sections),
        l10n.taskCount(inside.tasks),
      ),
      confirm: l10n.deleteList,
      offerArchive: !list.archived,
    );
    if (!mounted) return;
    switch (choice) {
      case _DeleteChoice.archive:
        await _archive(list);
      case _DeleteChoice.delete:
        final undo = await vm.deleteList(list);
        if (undo == null || !mounted) return;
        snack(l10n.deletedNamed(list.name), undo: () => vm.undo(undo));
        Navigator.of(context).pop();
      case null:
        break;
    }
  }

  Future<_DeleteChoice?> _confirmDelete(
    String name,
    String body, {
    required String confirm,
    bool offerArchive = false,
  }) => showDialog<_DeleteChoice>(
    context: context,
    builder: (context) {
      final c = context.rod;
      void close([_DeleteChoice? choice]) => Navigator.pop(context, choice);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.deleteNamedTitle(name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(body),
            const SizedBox(height: RodSpace.lg),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.danger,
                foregroundColor: c.onAccent,
              ),
              onPressed: () => close(_DeleteChoice.delete),
              child: Text(confirm),
            ),
            if (offerArchive) ...[
              const SizedBox(height: RodSpace.sm),
              OutlinedButton(
                onPressed: () => close(_DeleteChoice.archive),
                child: Text(l10n.archiveInstead),
              ),
            ],
            const SizedBox(height: RodSpace.xs),
            TextButton(onPressed: close, child: Text(l10n.cancel)),
          ],
        ),
      );
    },
  );

  // ---- section actions ---------------------------------------------------

  Future<void> _addSection() async {
    final name = await showNameSheet(context, title: l10n.addSection);
    if (name != null) await vm.addSection(widget.listId!, name);
  }

  Future<void> _onSectionAction(_SectionAction action, Section section) async {
    switch (action) {
      case _SectionAction.addTask:
        _add(sectionId: section.id);
      case _SectionAction.rename:
        final name = await showNameSheet(
          context,
          title: l10n.renameSection,
          initial: section.name,
        );
        if (name != null) await vm.saveSection(section.copyWith(name: name));
      case _SectionAction.moveUp:
        await vm.moveSection(section, -1);
      case _SectionAction.moveDown:
        await vm.moveSection(section, 1);
      case _SectionAction.delete:
        final tasks = vm.tasks.where((t) => t.sectionId == section.id).length;
        if (tasks > 0) {
          final choice = await _confirmDelete(
            section.name,
            l10n.deleteSectionBody(l10n.taskCount(tasks)),
            confirm: l10n.deleteSection,
          );
          if (choice == null || !mounted) return;
        }
        final undo = await vm.deleteSection(section);
        if (undo != null && mounted) {
          snack(l10n.deletedNamed(section.name), undo: () => vm.undo(undo));
        }
    }
  }

  // ---- building ----------------------------------------------------------

  Widget _listMenu(TaskList list) => PopupMenuButton<_ListAction>(
    tooltip: l10n.listActions,
    icon: Icon(Icons.more_vert_rounded, color: context.rod.icon),
    onSelected: (a) => _onListAction(a, list),
    itemBuilder: (context) => [
      rodMenuItem(
        context,
        _ListAction.edit,
        Icons.edit_outlined,
        l10n.editList,
      ),
      if (context.config.sections)
        rodMenuItem(
          context,
          _ListAction.addSection,
          Icons.segment_rounded,
          l10n.addSection,
        ),
      rodMenuItem(
        context,
        _ListAction.favourite,
        Icons.star_outline_rounded,
        list.favourite ? l10n.removeFavourite : l10n.addFavourite,
      ),
      rodMenuItem(
        context,
        _ListAction.duplicate,
        Icons.copy_rounded,
        l10n.duplicate,
      ),
      rodMenuItem(
        context,
        _ListAction.archive,
        list.archived ? Icons.unarchive_outlined : Icons.archive_outlined,
        list.archived ? l10n.restoreAction : l10n.archiveAction,
      ),
      rodMenuItem(
        context,
        _ListAction.delete,
        Icons.delete_outline_rounded,
        l10n.deleteAction,
        danger: true,
      ),
    ],
  );

  Widget _sectionMenu(Section section, int index, int last) =>
      PopupMenuButton<_SectionAction>(
        tooltip: l10n.sectionActions(section.name),
        icon: Icon(Icons.more_vert_rounded, color: context.rod.icon, size: 20),
        onSelected: (a) => _onSectionAction(a, section),
        itemBuilder: (context) => [
          rodMenuItem(
            context,
            _SectionAction.addTask,
            Icons.add_rounded,
            l10n.addTaskAction,
          ),
          rodMenuItem(
            context,
            _SectionAction.rename,
            Icons.edit_outlined,
            l10n.renameSection,
          ),
          if (index > 0)
            rodMenuItem(
              context,
              _SectionAction.moveUp,
              Icons.arrow_upward_rounded,
              l10n.menuMoveUp,
            ),
          if (index < last)
            rodMenuItem(
              context,
              _SectionAction.moveDown,
              Icons.arrow_downward_rounded,
              l10n.menuMoveDown,
            ),
          rodMenuItem(
            context,
            _SectionAction.delete,
            Icons.delete_outline_rounded,
            l10n.deleteSection,
            danger: true,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final list = vm.listById(widget.listId);
    // Just deleted; the screen is about to close.
    if (widget.listId != null && list == null) return const Scaffold();

    final name = list?.name ?? l10n.inbox;
    final parent = vm.listById(list?.parentId);
    final open = vm.openCount(widget.listId);
    final sections = vm.sectionsOf(widget.listId);
    final done = vm.completedIn(widget.listId);
    final List<Task> loose = vm.tasksIn(widget.listId, null);

    return DetailScaffold(
      title: name,
      action: list == null ? null : _listMenu(list),
      onAdd: _add,
      addHint: l10n.addToList(name),
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: name,
            subtitle: parent == null
                ? l10n.allSubtitle(open)
                : l10n.listInside(parent.name, open),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: RodSpace.lg)),
        if (open == 0 && sections.isEmpty && done.isEmpty)
          SliverToBoxAdapter(
            child: Column(
              children: [
                EmptyState(
                  title: l10n.emptyListTitle,
                  body: list == null ? l10n.emptyInboxBody : l10n.emptyListBody,
                ),
                if (list != null && context.config.sections)
                  OutlinedButton(
                    onPressed: _addSection,
                    child: Text(l10n.addSection),
                  ),
              ],
            ),
          ),
        SliverList.list(children: taskRows(loose, among: loose)),
        for (final (i, s) in sections.indexed) ...[
          SliverToBoxAdapter(
            key: ValueKey('section-${s.id}'),
            child: SectionHeader(
              section: s,
              count: vm.tasksIn(widget.listId, s.id).length,
              onFold: () => vm.saveSection(s.copyWith(folded: !s.folded)),
              menu: _sectionMenu(s, i, sections.length - 1),
            ),
          ),
          if (!s.folded)
            SliverList.list(
              children: taskRows(
                vm.tasksIn(widget.listId, s.id),
                among: vm.tasksIn(widget.listId, s.id),
              ),
            ),
        ],
        if (done.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Overline(l10n.completedSection(done.length)),
          ),
          SliverList.list(children: taskRows(done)),
        ],
      ],
    );
  }
}
