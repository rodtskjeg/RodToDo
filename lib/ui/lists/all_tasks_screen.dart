import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../settings/settings_controller.dart';
import '../tasks/quick_add_sheet.dart';
import '../tasks/task_actions.dart';
import '../tasks/task_list_view_model.dart';
import '../tasks/view_options_sheet.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/page_header.dart';
import '../widgets/status_views.dart';

/// Every task outside the archive in one manual order.
class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({super.key});

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen>
    with TaskActions<AllTasksScreen> {
  int? _dragFrom;

  Future<void> _clearCompleted() async {
    final removed = await vm.clearCompleted();
    if (removed != null && mounted) {
      snack(
        l10n.completedCleared(removed.count),
        undo: () => vm.undo(removed.undo),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final open = vm.openTasks, done = vm.completedTasks;
    final view = context.watch<SettingsController>().viewOf('all');
    return DetailScaffold(
      title: l10n.allTasksTitle,
      action: const ViewOptionsButton(viewKey: 'all'),
      bottom: selectionBar(),
      onAdd: () => showQuickAddSheet(context, date: null),
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: l10n.allTasksTitle,
            subtitle: l10n.allSubtitle(open.length),
            progress: (done.length, open.length + done.length),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: RodSpace.lg)),
        if (open.isEmpty && done.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(title: l10n.emptyTitle, body: l10n.emptyBody),
          ),
        if (selecting || !view.isManual)
          ...groupSlivers(open, view)
        else
          // Press and hold to drag; release without moving to open the menu.
          SliverReorderableList(
            itemCount: open.length,
            onReorderStart: (i) {
              HapticFeedback.mediumImpact();
              _dragFrom = i;
            },
            onReorderEnd: (insertIndex) {
              final from = _dragFrom;
              _dragFrom = null;
              if (from != null &&
                  (insertIndex == from || insertIndex == from + 1)) {
                final task = open[from];
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) menuFromKey(task, among: open);
                });
              }
            },
            onReorderItem: (from, to) => vm.reorderOpen(from, to),
            proxyDecorator: (child, _, animation) => AnimatedBuilder(
              animation: animation,
              builder: (context, child) => Transform.scale(
                scale: 1 + 0.02 * Curves.easeOut.transform(animation.value),
                child: Material(type: MaterialType.transparency, child: child),
              ),
              child: child,
            ),
            itemBuilder: (context, i) => ReorderableDelayedDragStartListener(
              key: ValueKey(open[i].id),
              index: i,
              child: taskRow(open[i], longPressMenu: false, among: open),
            ),
          ),
        if (done.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Overline(
              l10n.completedSection(done.length),
              trailing: TextButton(
                onPressed: _clearCompleted,
                child: Text(l10n.clearCompleted),
              ),
            ),
          ),
          SliverList.list(children: taskRows(done)),
        ],
      ],
    );
  }
}
