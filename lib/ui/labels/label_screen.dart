import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
import '../widgets/status_views.dart';

enum _LabelAction { rename, delete }

/// Open tasks with one label, grouped by list.
class LabelScreen extends StatefulWidget {
  const LabelScreen({super.key, required this.labelId});

  final int labelId;

  @override
  State<LabelScreen> createState() => _LabelScreenState();
}

class _LabelScreenState extends State<LabelScreen>
    with TaskActions<LabelScreen> {
  Future<void> _onAction(_LabelAction action, Label label) async {
    switch (action) {
      case _LabelAction.rename:
        final name = await showNameSheet(
          context,
          title: l10n.renameLabel,
          initial: label.name,
          maxLength: 60,
          check: (name) =>
              vm.labelNameTaken(name, except: label) ? l10n.labelTaken : null,
        );
        if (name != null) await vm.renameLabel(label, name);
      case _LabelAction.delete:
        final undo = await vm.deleteLabel(label);
        if (undo == null || !mounted) return;
        snack(l10n.deletedNamed(label.name), undo: () => vm.undo(undo));
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final label = vm.labels.where((x) => x.id == widget.labelId).firstOrNull;
    // Just deleted; the screen is about to close.
    if (label == null) return const Scaffold();

    final tasks = vm.tasksWithLabel(label.id);
    final byList = <int?, List<Task>>{};
    for (final t in tasks) {
      byList.putIfAbsent(t.listId, () => []).add(t);
    }

    return DetailScaffold(
      title: label.name,
      action: PopupMenuButton<_LabelAction>(
        tooltip: l10n.labelActions,
        icon: Icon(Icons.more_vert_rounded, color: context.rod.icon),
        onSelected: (a) => _onAction(a, label),
        itemBuilder: (context) => [
          rodMenuItem(
            context,
            _LabelAction.rename,
            Icons.edit_outlined,
            l10n.renameLabel,
          ),
          rodMenuItem(
            context,
            _LabelAction.delete,
            Icons.delete_outline_rounded,
            l10n.deleteLabel,
            danger: true,
          ),
        ],
      ),
      bottom: selectionBar(),
      onAdd: () => showQuickAddSheet(context, date: null, labelIds: {label.id}),
      addHint: l10n.addWithLabel(label.name),
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: label.name,
            subtitle: l10n.labelSubtitle(tasks.length, byList.length),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: RodSpace.lg)),
        if (tasks.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              title: l10n.emptyLabelTitle,
              body: l10n.emptyLabelBody,
            ),
          ),
        for (final MapEntry(key: listId, value: inList) in byList.entries) ...[
          SliverToBoxAdapter(
            child: Overline(vm.listById(listId)?.name ?? l10n.inbox),
          ),
          SliverList.list(children: taskRows(inList)),
        ],
      ],
    );
  }
}
