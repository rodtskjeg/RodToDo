import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/rod_sheet.dart';

/// Choose, find or create labels. Every tap calls [onChanged] at once.
Future<void> showLabelPicker(
  BuildContext context, {
  required Set<int> selected,
  required ValueChanged<Set<int>> onChanged,
}) => showRodSheet<void>(
  context,
  title: AppLocalizations.of(context).labelsTitle,
  builder: (_) => _LabelPicker(selected: selected, onChanged: onChanged),
);

class _LabelPicker extends StatefulWidget {
  const _LabelPicker({required this.selected, required this.onChanged});

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  State<_LabelPicker> createState() => _LabelPickerState();
}

class _LabelPickerState extends State<_LabelPicker> {
  final _query = TextEditingController();
  late Set<int> _selected = widget.selected;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _select(Set<int> ids) {
    setState(() => _selected = ids);
    widget.onChanged(ids);
  }

  Future<void> _create() async {
    final label = await context.read<TaskListViewModel>().createLabel(
      _query.text,
    );
    if (label == null || !mounted) return;
    _query.clear();
    _select({..._selected, label.id});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    final vm = context.watch<TaskListViewModel>();
    final query = _query.text.trim();
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(RodRadius.md),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.findOrCreate),
        TextField(
          controller: _query,
          maxLength: 60,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _create(),
          decoration: const InputDecoration(counterText: ''),
        ),
        const SizedBox(height: RodSpace.sm),
        for (final label in vm.labels)
          if (label.name.toLowerCase().contains(query.toLowerCase()))
            ListTile(
              key: ValueKey(label.id),
              leading: Icon(Icons.sell_outlined, color: c.icon),
              title: Text(label.name, style: context.text.bodyLarge),
              trailing: _selected.contains(label.id)
                  ? Icon(Icons.check_rounded, color: c.icon)
                  : null,
              selected: _selected.contains(label.id),
              shape: shape,
              minTileHeight: 52,
              onTap: () => _select(
                _selected.contains(label.id)
                    ? _selected.difference({label.id})
                    : {..._selected, label.id},
              ),
            ),
        if (query.isNotEmpty && !vm.labelNameTaken(query))
          ListTile(
            leading: Icon(Icons.add_rounded, color: c.icon),
            title: Text(l.createNamed(query), style: context.text.bodyLarge),
            shape: shape,
            minTileHeight: 52,
            onTap: _create,
          ),
        const SizedBox(height: RodSpace.lg),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.doneAction),
        ),
      ],
    );
  }
}
