import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/organise.dart';
import '../../l10n/app_localizations.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/options_sheet.dart';
import '../widgets/rod_sheet.dart';

/// Creates a list, or edits [list]. Returns true when it was saved.
Future<bool> showListEditor(BuildContext context, {TaskList? list}) async {
  final l = AppLocalizations.of(context);
  final saved = await showRodSheet<bool>(
    context,
    title: list == null ? l.newList : l.editList,
    builder: (_) => _ListEditor(list: list),
  );
  return saved ?? false;
}

String colourName(AppLocalizations l, ListColor color) => switch (color) {
  ListColor.blue => l.colourBlue,
  ListColor.violet => l.colourViolet,
  ListColor.mint => l.colourMint,
  ListColor.amber => l.colourAmber,
  ListColor.rose => l.colourRose,
  ListColor.slate => l.colourSlate,
};

class _ListEditor extends StatefulWidget {
  const _ListEditor({this.list});
  final TaskList? list;

  @override
  State<_ListEditor> createState() => _ListEditorState();
}

class _ListEditorState extends State<_ListEditor> {
  late final _name = TextEditingController(text: widget.list?.name);
  late ListColor _color = widget.list?.color ?? ListColor.blue;
  late int? _parentId = widget.list?.parentId;
  late bool _favourite = widget.list?.favourite ?? false;
  bool _nameError = false;
  bool _saving = false;

  TaskListViewModel get _vm => context.read<TaskListViewModel>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickParent() async {
    final l = AppLocalizations.of(context);
    // 0 stands for "no other list"; stored ids start at 1.
    final choice = await showOptionsSheet<int>(
      context,
      title: l.insideLabel,
      selected: _parentId ?? 0,
      options: [
        Option(0, l.insideNone),
        for (final p in _vm.possibleParents(widget.list)) Option(p.id, p.name),
      ],
    );
    if (choice != null && mounted) {
      setState(() => _parentId = choice.value == 0 ? null : choice.value);
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    setState(() => _saving = true);
    final list = widget.list;
    final bool saved;
    if (list == null) {
      final created = await _vm.createList(
        name: _name.text,
        color: _color,
        parentId: _parentId,
        favourite: _favourite,
      );
      saved = created != null;
    } else {
      saved = await _vm.saveList(
        list.copyWith(
          name: _name.text,
          color: _color,
          parentId: () => _parentId,
          favourite: _favourite,
        ),
      );
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.nameLabel),
        TextField(
          controller: _name,
          autofocus: widget.list == null,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_nameError) setState(() => _nameError = false);
          },
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            errorText: _nameError ? l.nameRequired : null,
            counterText: '',
          ),
        ),
        const SizedBox(height: RodSpace.lg),
        FieldLabel(l.colourLabel(colourName(l, _color))),
        Wrap(
          spacing: RodSpace.xs,
          children: [
            for (final color in ListColor.values)
              _Swatch(
                color: context.listColor(color),
                label: colourName(l, color),
                selected: color == _color,
                onTap: () => setState(() => _color = color),
              ),
          ],
        ),
        const SizedBox(height: RodSpace.sm),
        ValueRow(
          icon: Icons.format_list_bulleted_rounded,
          label: l.insideLabel,
          value: _vm.listById(_parentId)?.name ?? l.insideNone,
          onTap: _pickParent,
        ),
        MergeSemantics(
          child: ValueRow(
            icon: Icons.star_outline_rounded,
            label: l.favouriteLabel,
            onTap: () => setState(() => _favourite = !_favourite),
            trailing: Switch(
              value: _favourite,
              onChanged: (v) => setState(() => _favourite = v),
            ),
          ),
        ),
        const SizedBox(height: RodSpace.lg),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(widget.list == null ? l.createList : l.saveAction),
        ),
      ],
    );
  }
}

/// Colour choice: 28 px dot in a 48 px target; a ring marks the selected one.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 2,
                color: selected ? context.rod.textPrimary : Colors.transparent,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    ),
  );
}
