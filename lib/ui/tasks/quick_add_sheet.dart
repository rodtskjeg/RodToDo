import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../labels/label_picker_sheet.dart';
import '../theme/rod_colors.dart';
import '../widgets/options_sheet.dart';
import '../widgets/rod_chip.dart';
import '../widgets/rod_sheet.dart';
import 'pickers.dart';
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
    draft: TaskDraft(
      title: '',
      dueDate: date,
      listId: listId,
      sectionId: sectionId,
      labelIds: labelIds,
    ),
  ),
);

/// Enter also saves.
class _QuickAddForm extends StatefulWidget {
  const _QuickAddForm({required this.draft});

  final TaskDraft draft;

  @override
  State<_QuickAddForm> createState() => _QuickAddFormState();
}

class _QuickAddFormState extends State<_QuickAddForm> {
  final _controller = TextEditingController();
  bool _saving = false;
  late DateTime? _due = widget.draft.dueDate;
  late int? _listId = widget.draft.listId;
  late int? _sectionId = widget.draft.sectionId;
  late Set<int> _labelIds = widget.draft.labelIds;
  Priority _priority = Priority.none;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final (changed, date) = await pickDueDate(
      context,
      today: context.read<TaskListViewModel>().today,
      current: _due,
    );
    if (changed && mounted) setState(() => _due = date);
  }

  Future<void> _pickList() async {
    final (:changed, :id) = await pickList(context, _listId);
    if (!changed || !mounted) return;
    setState(() {
      _listId = id;
      _sectionId = null;
    });
  }

  Future<void> _pickPriority() async {
    final p = await pickPriority(context, _priority);
    if (p != null && mounted) setState(() => _priority = p);
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    final added = await context.read<TaskListViewModel>().add(
      TaskDraft(
        title: _controller.text,
        dueDate: _due,
        priority: _priority,
        listId: _listId,
        sectionId: _sectionId,
        labelIds: _labelIds,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (added) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<TaskListViewModel>();
    final labels = vm.labelNames(_labelIds);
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
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: l.addTaskPlaceholder,
            counterText: '',
          ),
        ),
        const SizedBox(height: RodSpace.sm),
        Wrap(
          spacing: RodSpace.sm,
          children: [
            RodChip(
              icon: Icons.event_outlined,
              label: _due == null
                  ? l.chipDate
                  : dayLabel(context, _due!, vm.today),
              selected: _due != null,
              onTap: _pickDate,
            ),
            RodChip(
              icon: _listId == null
                  ? Icons.inbox_outlined
                  : Icons.format_list_bulleted_rounded,
              label: vm.listById(_listId)?.name ?? l.inbox,
              selected: _listId != null,
              onTap: _pickList,
            ),
            RodChip(
              icon: Icons.flag_outlined,
              label: _priority == Priority.none
                  ? l.chipPriority
                  : priorityName(l, _priority),
              selected: _priority != Priority.none,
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
