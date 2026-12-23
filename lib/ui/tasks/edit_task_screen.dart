import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../data/repositories/task_repository.dart' show Changes;
import '../../domain/task.dart';
import '../core/dates.dart';
import '../core/schedule_text.dart';
import '../labels/label_picker_sheet.dart';
import '../settings/settings_controller.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/page_header.dart';
import '../widgets/options_sheet.dart';
import '../widgets/rod_checkbox.dart';
import '../widgets/rod_sheet.dart';
import 'comments_section.dart';
import 'pickers.dart';
import 'schedule_pickers.dart';
import 'task_actions.dart';
import 'task_list_view_model.dart';

/// Result of the edit screen; tells the list to offer Undo.
class TaskDeleted {
  const TaskDeleted(this.task, this.undo);
  final Task task;
  final Changes undo;
}

/// Edit one task. Every change saves on its own; there is no Save button.
class EditTaskScreen extends StatefulWidget {
  const EditTaskScreen({super.key, required this.task});

  final Task task;

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen>
    with TaskActions<EditTaskScreen> {
  late final _title = TextEditingController(text: widget.task.title);
  late final _note = TextEditingController(text: widget.task.note ?? '');
  Timer? _debounce;
  bool _titleError = false;

  /// The stored task: sub-tasks and Undo can change it from outside.
  Task get _task => vm.taskById(widget.task.id) ?? widget.task;

  @override
  void dispose() {
    _debounce?.cancel();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final empty = _title.text.trim().isEmpty;
    if (empty != _titleError) setState(() => _titleError = empty);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _flushText);
  }

  /// Saves typed text now instead of after the short pause.
  void _flushText() {
    _debounce?.cancel();
    final title = _title.text.trim();
    final note = _note.text.trim();
    // Keep the last valid title, and never bring back a deleted task.
    if (title.isEmpty || vm.taskById(widget.task.id) == null) return;
    final next = _task.copyWith(
      title: title,
      note: () => note.isEmpty ? null : note,
    );
    if (next != _task) vm.save(next);
  }

  Future<void> _pickList() async {
    final (:changed, :id) = await pickList(context, _task.listId);
    if (changed) await vm.moveTask(_task, listId: id);
  }

  Future<void> _pickSection() async {
    final (:changed, :id) = await pickSection(
      context,
      _task.listId!,
      _task.sectionId,
    );
    if (changed) {
      await vm.moveTask(_task, listId: _task.listId, sectionId: id);
    }
  }

  Future<void> _pickTime() async {
    final auto =
        context.config.reminders &&
        context.read<SettingsController>().autoReminder;
    final (:changed, :value) = await pickTime(context, _task.dueTime);
    if (!changed) return;
    final remind = auto && value != null && _task.dueTime == null;
    await vm.save(
      _task.copyWith(
        dueTime: () => value,
        reminders: remind ? const {0} : null,
      ),
    );
    if (remind && mounted) await allowReminders(context);
  }

  Future<void> _pickDuration() async {
    final (:changed, :value) = await pickDuration(context, _task.duration);
    if (changed) await vm.save(_task.copyWith(duration: () => value));
  }

  Future<void> _pickReminders() async {
    await showReminderPicker(
      context,
      selected: _task.reminders,
      onChanged: (r) => vm.save(_task.copyWith(reminders: r)),
    );
    if (_task.reminders.isNotEmpty && mounted) await allowReminders(context);
  }

  Future<void> _pickRepeat() async {
    final (:changed, :value) = await pickRepeat(
      context,
      _task.repeat,
      _task.dueDate ?? vm.today,
    );
    if (changed) await vm.save(_task.withRepeat(value, vm.today));
  }

  Future<void> _pickDeadline() async {
    final (changed, date) = await pickDueDate(
      context,
      today: vm.today,
      current: _task.deadline,
      title: l10n.deadlineLabel,
      noneLabel: l10n.deadlineNone,
    );
    if (changed) await vm.save(_task.copyWith(deadline: () => date));
  }

  Future<void> _delete() async {
    _flushText();
    final task = _task;
    final undo = await vm.delete(task);
    if (undo != null && mounted) {
      Navigator.of(context).pop(TaskDeleted(task, undo));
    }
  }

  Widget _subtaskRow(Task t) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: () => editTask(t),
      borderRadius: BorderRadius.circular(RodRadius.xl),
      child: Padding(
        padding: const EdgeInsets.only(left: 4, right: 14),
        child: Row(
          children: [
            RodCheckbox(
              value: t.done,
              onChanged: () => toggleTask(t),
              semanticLabel: t.done
                  ? l10n.markOpen(t.title)
                  : l10n.markDone(t.title),
            ),
            const SizedBox(width: RodSpace.xs),
            Expanded(
              child: Text(
                t.title,
                style: context.text.bodyMedium!.copyWith(
                  color: t.done ? context.rod.textMuted : null,
                  decoration: t.done ? TextDecoration.lineThrough : null,
                  decorationColor: context.rod.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _subtasks(Task task) {
    final subs = vm.subtasksOf(task.id);
    final canAdd = context.config.subtasks && vm.canAddSubtask(task);
    if (subs.isEmpty && !canAdd) return const [];
    final (done, total) = vm.subtaskProgress(task);
    return [
      const SizedBox(height: RodSpace.sm),
      Overline(
        subs.isEmpty ? l10n.subtasksEmpty : l10n.subtasksSection(done, total),
      ),
      RowGroup(
        children: [
          for (final t in subs)
            KeyedSubtree(key: ValueKey(t.id), child: _subtaskRow(t)),
          if (canAdd)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextButton(
                  onPressed: () => addSubtask(task),
                  child: Text(l10n.addSubtask),
                ),
              ),
            ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final c = context.rod;
    final task = _task;
    final today = vm.today;
    final due = task.dueDate, time = task.dueTime;
    final overdue = due != null && daysBetween(today, due) < 0 && !task.done;
    final dueText = due == null
        ? l10n.dateNone
        : overdue
        ? l10n.overdueLabel(dayLabel(context, due, today))
        : dayLabel(context, due, today);
    final created = DateFormat.MMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(task.createdAt.toLocal());
    final sections = task.listId == null
        ? const <Object>[]
        : vm.sectionsOf(task.listId);
    final labels = vm.labelNames(task.labelIds);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _flushText();
      },
      child: DetailScaffold(
        title: l10n.editTaskTitle,
        action: IconButton(
          tooltip: l10n.deleteTask,
          onPressed: _delete,
          icon: Icon(Icons.delete_outline_rounded, color: c.danger),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FieldLabel(l10n.titleLabel),
                TextField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => _onTextChanged(),
                  decoration: InputDecoration(
                    errorText: _titleError ? l10n.titleRequired : null,
                  ),
                ),
                const SizedBox(height: RodSpace.lg),
                FieldLabel(l10n.noteLabel),
                TextField(
                  controller: _note,
                  minLines: 1,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => _onTextChanged(),
                  decoration: InputDecoration(hintText: l10n.notePlaceholder),
                ),
                const SizedBox(height: RodSpace.lg),
                RowGroup(
                  children: [
                    ValueRow(
                      icon: Icons.format_list_bulleted_rounded,
                      label: l10n.listLabel,
                      value: vm.listById(task.listId)?.name ?? l10n.inbox,
                      onTap: _pickList,
                    ),
                    // Sub-tasks always follow their parent's section.
                    if (sections.isNotEmpty && task.parentId == null)
                      ValueRow(
                        icon: Icons.segment_rounded,
                        label: l10n.sectionLabel,
                        value:
                            vm.sectionById(task.sectionId)?.name ??
                            l10n.noSection,
                        onTap: _pickSection,
                      ),
                    ValueRow(
                      icon: Icons.event_outlined,
                      label: l10n.dueDateLabel,
                      value: dueText,
                      valueColor: overdue ? c.danger : null,
                      onTap: () => setDue(_task),
                    ),
                    if (due != null)
                      ValueRow(
                        icon: Icons.schedule_rounded,
                        label: l10n.timeLabel,
                        value: time == null
                            ? l10n.timeNone
                            : timeText(context, time),
                        onTap: _pickTime,
                      ),
                    if (time != null) ...[
                      ValueRow(
                        icon: Icons.timelapse_rounded,
                        label: l10n.durationLabel,
                        value: task.duration == null
                            ? l10n.durationNone
                            : lengthText(l10n, task.duration!),
                        onTap: _pickDuration,
                      ),
                      if (context.config.reminders || task.reminders.isNotEmpty)
                        ValueRow(
                          icon: Icons.notifications_outlined,
                          label: l10n.remindersLabel,
                          value: task.reminders.isEmpty
                              ? l10n.remindersNone
                              : (task.reminders.toList()..sort())
                                    .map((m) => reminderText(l10n, m))
                                    .join(', '),
                          onTap: _pickReminders,
                        ),
                    ],
                    ValueRow(
                      icon: Icons.repeat_rounded,
                      label: l10n.repeatLabel,
                      value: task.repeat == null
                          ? l10n.repeatNone
                          : repeatText(context, task.repeat!),
                      onTap: _pickRepeat,
                    ),
                    ValueRow(
                      icon: Icons.hourglass_bottom_rounded,
                      label: l10n.deadlineLabel,
                      value: task.deadline == null
                          ? l10n.deadlineNone
                          : dayLabel(context, task.deadline!, today),
                      onTap: _pickDeadline,
                    ),
                    ValueRow(
                      icon: Icons.flag_outlined,
                      label: l10n.priorityLabel,
                      value: priorityName(l10n, task.priority),
                      onTap: () => setPriority(_task),
                    ),
                    if (context.config.labels || labels.isNotEmpty)
                      ValueRow(
                        icon: Icons.sell_outlined,
                        label: l10n.labelsTitle,
                        value: labels.isEmpty
                            ? l10n.labelsNone
                            : labels.join(', '),
                        onTap: () => showLabelPicker(
                          context,
                          selected: task.labelIds,
                          onChanged: (ids) =>
                              vm.save(_task.copyWith(labelIds: ids)),
                        ),
                      ),
                  ],
                ),
                ..._subtasks(task),
                if (context.config.comments ||
                    vm.commentsOf(task.id).isNotEmpty)
                  CommentsSection(task: task, snack: snack),
                const SizedBox(height: RodSpace.lg),
                OutlinedButton.icon(
                  onPressed: () {
                    _flushText();
                    toggleTask(_task);
                  },
                  icon: Icon(
                    task.done ? Icons.undo_rounded : Icons.check_rounded,
                  ),
                  label: Text(task.done ? l10n.markAsOpen : l10n.markAsDone),
                ),
                const SizedBox(height: RodSpace.lg),
                Text(
                  l10n.createdNote(created),
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall!.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
