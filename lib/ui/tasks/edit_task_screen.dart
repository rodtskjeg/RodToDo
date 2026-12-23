import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/glow_backdrop.dart';
import '../widgets/options_sheet.dart';
import 'task_list_view_model.dart';

/// Result of the edit screen; tells the list to offer Undo.
class TaskDeleted {
  const TaskDeleted(this.task);
  final Task task;
}

/// Edit one task. Every change saves on its own; there is no Save button.
class EditTaskScreen extends StatefulWidget {
  const EditTaskScreen({super.key, required this.task});

  final Task task;

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late Task _task = widget.task;
  late final _title = TextEditingController(text: widget.task.title);
  late final _note = TextEditingController(text: widget.task.note ?? '');
  Timer? _debounce;
  bool _titleError = false;

  TaskListViewModel get _vm => context.read<TaskListViewModel>();

  @override
  void dispose() {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      _flushText();
    }
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save(Task next) {
    _task = next;
    _vm.save(next);
    setState(() {});
  }

  void _onTextChanged() {
    final empty = _title.text.trim().isEmpty;
    if (empty != _titleError) setState(() => _titleError = empty);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _flushText);
  }

  void _flushText() {
    final title = _title.text.trim();
    final note = _note.text.trim();
    if (title.isEmpty) return; // Keep the last valid title.
    final next = _task.copyWith(
      title: title,
      note: () => note.isEmpty ? null : note,
    );
    if (next != _task) {
      _task = next;
      _vm.save(next);
    }
  }

  Future<void> _pickDate() async {
    final (changed, date) = await pickDueDate(
      context,
      today: _vm.today,
      current: _task.dueDate,
    );
    if (changed && mounted) _save(_task.copyWith(dueDate: () => date));
  }

  Future<void> _delete() async {
    _debounce?.cancel();
    await _vm.delete(_task);
    if (mounted) Navigator.of(context).pop(TaskDeleted(_task));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    final padding = MediaQuery.paddingOf(context);
    final today = _vm.today;
    final due = _task.dueDate;
    final overdue = due != null && daysBetween(today, due) < 0 && !_task.done;
    final dueText = due == null
        ? l.dateNone
        : overdue
        ? l.overdueLabel(dayLabel(context, due, today))
        : dayLabel(context, due, today);
    final created = DateFormat.MMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(_task.createdAt.toLocal());

    // Aligned so the label's box hugs the text (keeps contrast checks exact).
    Widget label(String text) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: RodSpace.xs, left: 2),
        child: Text(
          text,
          style: context.text.labelMedium!.copyWith(color: c.textSecondary),
        ),
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: GlowBackdrop()),
          ListView(
            padding: EdgeInsets.fromLTRB(
              18,
              padding.top + 8 + 60 + 16,
              18,
              padding.bottom + 24,
            ),
            children: [
              label(l.titleLabel),
              TextField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _onTextChanged(),
                decoration: InputDecoration(
                  errorText: _titleError ? l.titleRequired : null,
                ),
              ),
              const SizedBox(height: RodSpace.lg),
              label(l.noteLabel),
              TextField(
                controller: _note,
                minLines: 1,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _onTextChanged(),
                decoration: InputDecoration(hintText: l.notePlaceholder),
              ),
              const SizedBox(height: RodSpace.lg),
              RowGroup(
                children: [
                  ValueRow(
                    icon: Icons.event_outlined,
                    label: l.dueDateLabel,
                    value: dueText,
                    valueColor: overdue ? c.danger : null,
                    onTap: _pickDate,
                  ),
                  MergeSemantics(
                    child: ValueRow(
                      icon: Icons.flag_outlined,
                      label: l.priorityLabel,
                      value: _task.highPriority
                          ? l.highPriority
                          : l.priorityNormal,
                      onTap: () => _save(
                        _task.copyWith(highPriority: !_task.highPriority),
                      ),
                      trailing: Switch(
                        value: _task.highPriority,
                        onChanged: (v) =>
                            _save(_task.copyWith(highPriority: v)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: RodSpace.lg),
              OutlinedButton.icon(
                onPressed: () => _save(_task.copyWith(done: !_task.done)),
                icon: Icon(
                  _task.done ? Icons.undo_rounded : Icons.check_rounded,
                ),
                label: Text(_task.done ? l.markAsOpen : l.markAsDone),
              ),
              const SizedBox(height: RodSpace.lg),
              Text(
                l.createdNote(created),
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          Positioned(
            left: 18,
            right: 18,
            top: padding.top + 8,
            child: DetailBar(
              title: l.editTaskTitle,
              action: IconButton(
                tooltip: l.deleteTask,
                onPressed: _delete,
                icon: Icon(Icons.delete_outline_rounded, color: c.danger),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
