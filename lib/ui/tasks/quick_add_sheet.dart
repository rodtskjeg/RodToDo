import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../domain/quick_parse.dart';
import '../../domain/repeat.dart';
import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../core/schedule_text.dart';
import '../labels/label_picker_sheet.dart';
import '../settings/settings_controller.dart';
import '../theme/rod_colors.dart';
import '../widgets/options_sheet.dart';
import '../widgets/rod_chip.dart';
import '../widgets/rod_sheet.dart';
import 'pickers.dart';
import 'schedule_pickers.dart';
import 'smart_text_controller.dart';
import 'task_list_view_model.dart';

/// Opens the sheet for a new task with [date], list and labels already set.
Future<void> showQuickAddSheet(
  BuildContext context, {
  required DateTime? date,
  int? listId,
  int? sectionId,
  Set<int> labelIds = const {},
}) => showRodSheet<void>(
  context,
  title: AppLocalizations.of(context).newTaskTitle,
  builder: (_) => _QuickAddForm(
    date: date,
    listId: listId,
    sectionId: sectionId,
    labelIds: labelIds,
  ),
);

/// Fields the user set with a chip. They win over the typed text.
enum _Field { date, time, repeat, list, priority, deadline, duration }

/// Enter also saves.
class _QuickAddForm extends StatefulWidget {
  const _QuickAddForm({
    required this.date,
    required this.listId,
    required this.sectionId,
    required this.labelIds,
  });

  final DateTime? date;
  final int? listId, sectionId;
  final Set<int> labelIds;

  @override
  State<_QuickAddForm> createState() => _QuickAddFormState();
}

class _QuickAddFormState extends State<_QuickAddForm> {
  final _controller = SmartTextController();
  bool _saving = false;

  /// Off: the text is taken as typed.
  bool _smart = true;
  QuickParse _typed = const QuickParse(title: '');
  final _picked = <_Field>{};

  late DateTime? _date = widget.date;
  late int? _listId = widget.listId;
  late Set<int> _labelIds = widget.labelIds;
  int? _time, _duration;
  DateTime? _deadline;
  Repeat? _repeat;
  Priority _priority = Priority.none;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  T? _value<T>(_Field field, T? picked, T? typed) =>
      _picked.contains(field) ? picked : typed ?? picked;

  /// What the chips show and what gets saved.
  TaskDraft get _draft {
    final vm = context.read<TaskListViewModel>();
    final repeat = _value(_Field.repeat, _repeat, _typed.repeat);
    var date = _date;
    if (!_picked.contains(_Field.date) && _typed.dueDate != null) {
      // A time or repeat alone keeps a future day the screen suggested.
      final keep = !_typed.dateTyped && date != null && date.isAfter(vm.today);
      if (!keep) date = _typed.dueDate;
    }
    if (repeat != null) date = repeat.firstFrom(date ?? vm.today);
    final time = date == null
        ? null
        : _value(_Field.time, _time, _typed.dueTime);
    final listId = _value(_Field.list, _listId, _typed.listId);
    final remind =
        time != null &&
        context.config.reminders &&
        context.read<SettingsController>().autoReminder;
    return TaskDraft(
      title: _smart ? _typed.title : _controller.text,
      dueDate: date,
      dueTime: time,
      duration: time == null
          ? null
          : _value(_Field.duration, _duration, _typed.duration),
      deadline: _value(_Field.deadline, _deadline, _typed.deadline),
      repeat: date == null ? null : repeat?.startingOn(date),
      reminders: remind ? const {0} : const {},
      priority: _value(_Field.priority, _priority, _typed.priority)!,
      listId: listId,
      sectionId: listId == widget.listId ? widget.sectionId : null,
      labelIds: _labelIds,
    );
  }

  void _read() {
    final vm = context.read<TaskListViewModel>();
    final smart = _smart && context.config.smartInput;
    setState(() {
      _typed = smart
          ? parseQuickAdd(
              _controller.text,
              now: vm.now,
              language: Localizations.localeOf(context).languageCode,
              lists: [for (final n in vm.listTree) n.list],
              labels: vm.labels,
            )
          : QuickParse(title: _controller.text);
      _controller.ranges = _typed.ranges;
    });
  }

  void _pick(_Field field, VoidCallback change) {
    if (!mounted) return;
    setState(() {
      _picked.add(field);
      change();
    });
  }

  Future<void> _pickDate() async {
    final (changed, date) = await pickDueDate(
      context,
      today: context.read<TaskListViewModel>().today,
      current: _draft.dueDate,
    );
    if (changed) {
      _pick(_Field.date, () {
        _date = date;
        // Without a date nothing can repeat.
        if (date == null) {
          _repeat = null;
          _picked.add(_Field.repeat);
        }
      });
    }
  }

  Future<void> _pickTime() async {
    final (:changed, :value) = await pickTime(context, _draft.dueTime);
    if (changed) _pick(_Field.time, () => _time = value);
  }

  Future<void> _pickRepeat(DateTime due) async {
    final (:changed, :value) = await pickRepeat(context, _draft.repeat, due);
    if (changed) _pick(_Field.repeat, () => _repeat = value);
  }

  Future<void> _pickList() async {
    final (:changed, :id) = await pickList(context, _draft.listId);
    if (changed) _pick(_Field.list, () => _listId = id);
  }

  Future<void> _pickPriority() async {
    final p = await pickPriority(context, _draft.priority);
    if (p != null) _pick(_Field.priority, () => _priority = p);
  }

  Future<void> _pickDeadline() async {
    final l = AppLocalizations.of(context);
    final (changed, date) = await pickDueDate(
      context,
      today: context.read<TaskListViewModel>().today,
      current: _draft.deadline,
      title: l.deadlineLabel,
      noneLabel: l.deadlineNone,
    );
    if (changed) _pick(_Field.deadline, () => _deadline = date);
  }

  Future<void> _pickDuration() async {
    final (:changed, :value) = await pickDuration(context, _draft.duration);
    if (changed) _pick(_Field.duration, () => _duration = value);
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    final vm = context.read<TaskListViewModel>();
    final draft = _draft;
    // Outlives this sheet, to explain missing permission.
    final outside = Navigator.of(context).context;
    final ids = {...draft.labelIds};
    if (draft.title.trim().isNotEmpty) {
      for (final name in _typed.labels) {
        final label = await vm.createLabel(name);
        if (label != null) ids.add(label.id);
      }
    }
    final added = await vm.add(draft.withLabels(ids));
    if (!mounted) return;
    setState(() => _saving = false);
    if (!added) return;
    Navigator.of(context).pop();
    if (draft.reminders.isNotEmpty && outside.mounted) {
      await allowReminders(outside);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<TaskListViewModel>();
    final draft = _draft;
    final due = draft.dueDate;
    final labels = {...vm.labelNames(_labelIds), ..._typed.labels}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.taskFieldLabel),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 500,
          onChanged: (_) => _read(),
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: l.addTaskPlaceholder,
            helperText: context.config.smartInput ? l.quickAddExample : null,
            helperMaxLines: 3,
            counterText: '',
          ),
        ),
        const SizedBox(height: RodSpace.sm),
        Wrap(
          spacing: RodSpace.sm,
          children: [
            RodChip(
              icon: Icons.event_outlined,
              label: due == null
                  ? l.chipDate
                  : dayLabel(context, due, vm.today),
              selected: due != null,
              onTap: _pickDate,
            ),
            if (due != null) ...[
              RodChip(
                icon: Icons.schedule_rounded,
                label: draft.dueTime == null
                    ? l.timeLabel
                    : timeText(context, draft.dueTime!),
                selected: draft.dueTime != null,
                onTap: _pickTime,
              ),
              if (draft.duration != null)
                RodChip(
                  icon: Icons.timelapse_rounded,
                  label: lengthText(l, draft.duration!),
                  selected: true,
                  onTap: _pickDuration,
                ),
              RodChip(
                icon: Icons.repeat_rounded,
                label: draft.repeat == null
                    ? l.repeatLabel
                    : repeatText(context, draft.repeat!),
                selected: draft.repeat != null,
                onTap: () => _pickRepeat(due),
              ),
            ],
            if (draft.deadline != null)
              RodChip(
                icon: Icons.hourglass_bottom_rounded,
                label: l.deadlineBy(
                  dayLabel(context, draft.deadline!, vm.today),
                ),
                selected: true,
                onTap: _pickDeadline,
              ),
            RodChip(
              icon: draft.listId == null
                  ? Icons.inbox_outlined
                  : Icons.format_list_bulleted_rounded,
              label: vm.listById(draft.listId)?.name ?? l.inbox,
              selected: draft.listId != null,
              onTap: _pickList,
            ),
            RodChip(
              icon: Icons.flag_outlined,
              label: draft.priority == Priority.none
                  ? l.chipPriority
                  : priorityName(l, draft.priority),
              selected: draft.priority != Priority.none,
              onTap: _pickPriority,
            ),
            if (context.config.labels || labels.isNotEmpty)
              RodChip(
                icon: Icons.sell_outlined,
                label: labels.isEmpty ? l.labelsTitle : labels.join(', '),
                selected: labels.isNotEmpty,
                onTap: () => showLabelPicker(
                  context,
                  selected: _labelIds,
                  onChanged: (ids) {
                    if (mounted) setState(() => _labelIds = ids);
                  },
                ),
              ),
            if (_typed.ranges.isNotEmpty || !_smart)
              RodChip(
                icon: Icons.text_fields_rounded,
                label: _smart ? l.keepAsTyped : l.readText,
                selected: false,
                onTap: () {
                  _smart = !_smart;
                  _read();
                },
              ),
          ],
        ),
        const SizedBox(height: RodSpace.sm),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l.addTaskAction),
        ),
      ],
    );
  }
}
