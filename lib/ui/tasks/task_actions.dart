import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../data/repositories/task_repository.dart' show Changes;
import '../../data/settings_store.dart' show SwipeAction;
import '../../domain/task.dart';
import '../../domain/view_options.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../labels/label_picker_sheet.dart';
import '../settings/settings_controller.dart';
import '../theme/rod_colors.dart';
import '../widgets/menu_item.dart';
import '../widgets/options_sheet.dart';
import '../widgets/page_header.dart';
import '../widgets/rod_sheet.dart';
import '../widgets/swipe_to_act.dart';
import '../widgets/task_row.dart';
import 'edit_task_screen.dart';
import 'pickers.dart';
import 'selection_bar.dart';
import 'task_list_view_model.dart';
import 'view_options_sheet.dart';

enum _MenuAction {
  edit,
  select,
  setDue,
  setPriority,
  moveToList,
  addSubtask,
  duplicate,
  moveUp,
  moveDown,
  delete,
}

/// What every screen with task rows can do: complete, edit, reorder and
/// delete, with swipes, the long-press menu, Undo and error messages.
mixin TaskActions<T extends StatefulWidget> on State<T> {
  late final TaskListViewModel vm = context.read<TaskListViewModel>();
  final _rowKeys = <int, GlobalKey>{};

  /// Ids of selected tasks; null when not selecting.
  Set<int>? _selected;
  bool get selecting => _selected != null;

  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    vm.addListener(_showErrors);
  }

  @override
  void dispose() {
    vm.removeListener(_showErrors);
    super.dispose();
  }

  void _showErrors() {
    // Screens below this one also listen, but takeError reports only once
    // and all screens share one place for messages.
    if (!mounted) return;
    if (vm.takeError() == TaskError.saveFailed) snack(l10n.saveFailed);
  }

  void snack(String text, {VoidCallback? undo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 5),
          action: undo == null
              ? null
              : SnackBarAction(label: l10n.undo, onPressed: undo),
        ),
      );
  }

  Future<void> toggleTask(Task task) async {
    HapticFeedback.lightImpact();
    final wasOpen = !task.done;
    final undo = await vm.toggle(task);
    if (undo != null && wasOpen && mounted) {
      final now = vm.taskById(task.id);
      final next = now == null || now.done ? null : now.dueDate;
      snack(
        next == null
            ? l10n.taskCompleted(task.title)
            : l10n.repeatNext(task.title, dayLabel(context, next, vm.today)),
        undo: () => vm.undo(undo),
      );
    }
  }

  Future<void> deleteTask(Task task) async {
    final undo = await vm.delete(task);
    if (undo != null && mounted) {
      snack(l10n.taskDeleted(task.title), undo: () => vm.undo(undo));
    }
  }

  Future<void> editTask(Task task) async {
    final result = await Navigator.of(context).push<TaskDeleted>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: vm,
          child: EditTaskScreen(task: task),
        ),
      ),
    );
    if (result != null && mounted) {
      snack(
        l10n.taskDeleted(result.task.title),
        undo: () => vm.undo(result.undo),
      );
    }
  }

  Future<void> setDue(Task task) async {
    final (changed, date) = await pickDueDate(
      context,
      today: vm.today,
      current: task.dueDate,
    );
    if (changed) await vm.save(task.withDue(date));
  }

  Future<void> setPriority(Task task) async {
    final p = await pickPriority(context, task.priority);
    if (p != null) await vm.save(task.copyWith(priority: p));
  }

  Future<void> moveToList(Task task) async {
    final (:changed, :id) = await pickList(context, task.listId);
    if (!changed) return;
    final undo = await vm.moveTask(task, listId: id);
    if (undo != null && mounted) {
      snack(
        l10n.movedTo(vm.listById(id)?.name ?? l10n.inbox),
        undo: () => vm.undo(undo),
      );
    }
  }

  Future<void> addSubtask(Task task) async {
    final title = await showNameSheet(
      context,
      title: l10n.addSubtask,
      maxLength: 500,
    );
    if (title != null) await vm.addSubtask(task, title);
  }

  Future<void> duplicateTask(Task task) async {
    final copy = await vm.duplicateTask(task);
    if (copy != null && mounted) {
      snack(l10n.duplicated(task.title), undo: () => vm.delete(copy));
    }
  }

  bool _canAddSubtask(Task t) =>
      context.config.subtasks && !t.done && vm.canAddSubtask(t);

  bool _canMove(Task t, int delta, List<Task>? among) {
    if (among == null || t.done) return false;
    final i = among.indexWhere((x) => x.id == t.id);
    return i >= 0 && i + delta >= 0 && i + delta < among.length;
  }

  Future<void> showTaskMenu(Task task, Rect rect, {List<Task>? among}) async {
    HapticFeedback.mediumImpact();
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final action = await showMenu<_MenuAction>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(rect.right - 240, rect.bottom + 8, 240, 0),
        Offset.zero & overlay.size,
      ),
      constraints: const BoxConstraints(minWidth: 240),
      items: [
        rodMenuItem(
          context,
          _MenuAction.edit,
          Icons.edit_outlined,
          l10n.menuEdit,
        ),
        rodMenuItem(
          context,
          _MenuAction.select,
          Icons.checklist_rounded,
          l10n.selectAction,
        ),
        rodMenuItem(
          context,
          _MenuAction.setDue,
          Icons.event_outlined,
          l10n.menuSetDue,
        ),
        rodMenuItem(
          context,
          _MenuAction.setPriority,
          Icons.flag_outlined,
          l10n.menuSetPriority,
        ),
        rodMenuItem(
          context,
          _MenuAction.moveToList,
          Icons.arrow_forward_rounded,
          l10n.menuMoveToList,
        ),
        if (_canAddSubtask(task))
          rodMenuItem(
            context,
            _MenuAction.addSubtask,
            Icons.account_tree_outlined,
            l10n.addSubtask,
          ),
        rodMenuItem(
          context,
          _MenuAction.duplicate,
          Icons.copy_rounded,
          l10n.duplicate,
        ),
        if (_canMove(task, -1, among))
          rodMenuItem(
            context,
            _MenuAction.moveUp,
            Icons.arrow_upward_rounded,
            l10n.menuMoveUp,
          ),
        if (_canMove(task, 1, among))
          rodMenuItem(
            context,
            _MenuAction.moveDown,
            Icons.arrow_downward_rounded,
            l10n.menuMoveDown,
          ),
        rodMenuItem(
          context,
          _MenuAction.delete,
          Icons.delete_outline_rounded,
          l10n.swipeDelete,
          danger: true,
        ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MenuAction.edit:
        await editTask(task);
      case _MenuAction.select:
        _select({task.id});
      case _MenuAction.setDue:
        await setDue(task);
      case _MenuAction.setPriority:
        await setPriority(task);
      case _MenuAction.moveToList:
        await moveToList(task);
      case _MenuAction.addSubtask:
        await addSubtask(task);
      case _MenuAction.duplicate:
        await duplicateTask(task);
      case _MenuAction.moveUp:
        await vm.move(task, -1, among: among);
      case _MenuAction.moveDown:
        await vm.move(task, 1, among: among);
      case _MenuAction.delete:
        await deleteTask(task);
    }
  }

  void menuFromKey(Task task, {List<Task>? among}) {
    final box =
        _rowKeys[task.id]?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    showTaskMenu(task, box.localToGlobal(Offset.zero) & box.size, among: among);
  }

  // ---- several tasks -----------------------------------------------------

  void _select(Set<int>? ids) => setState(() => _selected = ids);

  void _toggleSelected(Task t) => _select(
    _selected!.contains(t.id)
        ? _selected!.difference({t.id})
        : {..._selected!, t.id},
  );

  /// The bar for the selected tasks, or null when not selecting.
  Widget? selectionBar() {
    final ids = _selected;
    if (ids == null) return null;
    final tasks = vm.tasks.where((t) => ids.contains(t.id)).toList();

    Future<void> run(Future<Changes?> change) async {
      final undo = await change;
      if (undo == null || !mounted) return;
      _select(null);
      snack(l10n.tasksChanged(tasks.length), undo: () => vm.undo(undo));
    }

    return SelectionBar(
      count: tasks.length,
      onClose: () => _select(null),
      actions: [
        (
          Icons.check_circle_outline_rounded,
          l10n.swipeComplete,
          () => run(vm.completeAll(tasks)),
        ),
        (
          Icons.event_outlined,
          l10n.menuSetDue,
          () async {
            final (changed, date) = await pickDueDate(context, today: vm.today);
            if (!changed) return;
            await run(vm.saveAll(tasks.map((t) => t.withDue(date))));
          },
        ),
        (
          Icons.flag_outlined,
          l10n.menuSetPriority,
          () async {
            final p = await pickPriority(context, null);
            if (p == null) return;
            await run(vm.saveAll(tasks.map((t) => t.copyWith(priority: p))));
          },
        ),
        (
          Icons.arrow_forward_rounded,
          l10n.menuMoveToList,
          () async {
            final picked = await pickList(context, null, showCurrent: false);
            if (picked.changed) await run(vm.moveAll(tasks, picked.id));
          },
        ),
        if (context.config.labels || vm.labels.isNotEmpty)
          (
            Icons.sell_outlined,
            l10n.addLabels,
            () async {
              var add = const <int>{};
              await showLabelPicker(
                context,
                selected: add,
                onChanged: (ids) => add = ids,
              );
              if (add.isEmpty) return;
              await run(
                vm.saveAll(
                  tasks.map(
                    (t) => t.copyWith(labelIds: {...t.labelIds, ...add}),
                  ),
                ),
              );
            },
          ),
        (
          Icons.delete_outline_rounded,
          l10n.swipeDelete,
          () => run(vm.deleteAll(tasks)),
        ),
      ],
    );
  }

  Swipe? _swipe(SwipeAction action, Task t) => switch (action) {
    SwipeAction.none => null,
    SwipeAction.complete => Swipe(
      icon: t.done ? Icons.undo_rounded : Icons.check_rounded,
      label: swipeName(l10n, action, done: t.done),
      onAct: () => toggleTask(t),
    ),
    SwipeAction.date => Swipe(
      icon: Icons.event_outlined,
      label: swipeName(l10n, action),
      onAct: () => setDue(t),
    ),
    SwipeAction.priority => Swipe(
      icon: Icons.flag_outlined,
      label: swipeName(l10n, action),
      onAct: () => setPriority(t),
    ),
    SwipeAction.move => Swipe(
      icon: Icons.arrow_forward_rounded,
      label: swipeName(l10n, action),
      onAct: () => moveToList(t),
    ),
    SwipeAction.delete => Swipe(
      icon: Icons.delete_outline_rounded,
      label: swipeName(l10n, action),
      onAct: () => deleteTask(t),
      deletes: true,
    ),
  };

  /// A task without gestures of its own, for example under the finger.
  Widget plainRow(Task t, {Key? key, VoidCallback? onTap}) => TaskRow(
    key: key,
    task: t,
    today: vm.today,
    subtasks: vm.subtaskProgress(t),
    labels: vm.labelNames(t.labelIds),
    selected: _selected?.contains(t.id),
    onToggle: () {},
    onTap: onTap,
  );

  Widget taskRow(
    Task t, {
    bool longPressMenu = true,
    bool swipe = true,
    List<Task>? among,
  }) {
    final key = _rowKeys.putIfAbsent(t.id, GlobalKey.new);
    if (selecting) {
      return Padding(
        padding: const EdgeInsets.only(bottom: RodSpace.md),
        child: plainRow(t, key: key, onTap: () => _toggleSelected(t)),
      );
    }
    final row = TaskRow(
      key: key,
      task: t,
      today: vm.today,
      subtasks: vm.subtaskProgress(t),
      labels: vm.labelNames(t.labelIds),
      onToggle: () => toggleTask(t),
      onTap: () => editTask(t),
      onLongPress: longPressMenu
          ? (rect) => showTaskMenu(t, rect, among: among)
          : null,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: RodSpace.md),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.menuEdit): () => editTask(t),
          CustomSemanticsAction(label: l10n.selectAction): () =>
              _select({t.id}),
          CustomSemanticsAction(label: l10n.menuSetDue): () => setDue(t),
          CustomSemanticsAction(label: l10n.menuSetPriority): () =>
              setPriority(t),
          CustomSemanticsAction(label: l10n.menuMoveToList): () =>
              moveToList(t),
          if (_canAddSubtask(t))
            CustomSemanticsAction(label: l10n.addSubtask): () => addSubtask(t),
          CustomSemanticsAction(label: l10n.duplicate): () => duplicateTask(t),
          if (_canMove(t, -1, among))
            CustomSemanticsAction(label: l10n.menuMoveUp): () =>
                vm.move(t, -1, among: among),
          if (_canMove(t, 1, among))
            CustomSemanticsAction(label: l10n.menuMoveDown): () =>
                vm.move(t, 1, among: among),
          CustomSemanticsAction(label: l10n.swipeDelete): () => deleteTask(t),
        },
        child: swipe
            ? SwipeToAct(
                itemKey: ValueKey('swipe-${t.id}'),
                right: _swipe(
                  context.watch<SettingsController>().swipeRight,
                  t,
                ),
                left: _swipe(context.watch<SettingsController>().swipeLeft, t),
                child: row,
              )
            : row,
      ),
    );
  }

  /// [tasks] sorted and grouped the way [view] asks for.
  List<Widget> groupSlivers(List<Task> tasks, ViewOptions view) => [
    for (final g in vm.arranged(tasks, view)) ...[
      if (view.group != TaskGrouping.none)
        SliverToBoxAdapter(
          child: Overline(groupTitle(context, g, view.group, vm.today)),
        ),
      SliverList.list(
        children: taskRows(g.tasks, among: view.isManual ? g.tasks : null),
      ),
    ],
  ];

  /// Rows for [tasks]; pass [among] to offer Move up and Move down.
  List<Widget> taskRows(List<Task> tasks, {List<Task>? among}) => [
    for (final t in tasks)
      KeyedSubtree(
        key: ValueKey(t.id),
        child: taskRow(t, among: among),
      ),
  ];
}

String swipeName(AppLocalizations l, SwipeAction action, {bool done = false}) =>
    switch (action) {
      SwipeAction.complete => done ? l.swipeReopen : l.swipeComplete,
      SwipeAction.date => l.menuSetDue,
      SwipeAction.priority => l.menuSetPriority,
      SwipeAction.move => l.menuMoveToList,
      SwipeAction.delete => l.swipeDelete,
      SwipeAction.none => l.swipeNothing,
    };
