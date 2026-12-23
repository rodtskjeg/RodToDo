import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../theme/rod_colors.dart';
import '../widgets/menu_item.dart';
import '../widgets/options_sheet.dart';
import '../widgets/rod_sheet.dart';
import '../widgets/swipe_to_act.dart';
import '../widgets/task_row.dart';
import 'edit_task_screen.dart';
import 'pickers.dart';
import 'task_list_view_model.dart';

enum _MenuAction {
  edit,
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

  Widget taskRow(Task t, {bool longPressMenu = true, List<Task>? among}) {
    final key = _rowKeys.putIfAbsent(t.id, GlobalKey.new);
    return Padding(
      padding: const EdgeInsets.only(bottom: RodSpace.md),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.menuEdit): () => editTask(t),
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
        child: SwipeToAct(
          itemKey: ValueKey('swipe-${t.id}'),
          done: t.done,
          onToggle: () => toggleTask(t),
          onDelete: () => deleteTask(t),
          child: TaskRow(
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
          ),
        ),
      ),
    );
  }

  /// Rows for [tasks]; pass [among] to offer Move up and Move down.
  List<Widget> taskRows(List<Task> tasks, {List<Task>? among}) => [
    for (final t in tasks)
      KeyedSubtree(
        key: ValueKey(t.id),
        child: taskRow(t, among: among),
      ),
  ];
}
