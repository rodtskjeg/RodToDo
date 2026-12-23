import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../theme/rod_colors.dart';
import '../widgets/glass.dart';
import '../widgets/glow_backdrop.dart';
import '../widgets/quick_add_bar.dart';
import '../widgets/status_views.dart';
import '../widgets/swipe_to_act.dart';
import '../widgets/task_row.dart';
import 'quick_add_sheet.dart';
import 'task_list_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TaskListViewModel _vm = context.read<TaskListViewModel>();

  @override
  void initState() {
    super.initState();
    _vm.addListener(_showErrors);
  }

  @override
  void dispose() {
    _vm.removeListener(_showErrors);
    super.dispose();
  }

  void _showErrors() {
    if (_vm.takeError() == TaskError.saveFailed && mounted) {
      _snack(AppLocalizations.of(context).saveFailed);
    }
  }

  void _snack(String text, {VoidCallback? undo}) {
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 5),
          action:
              undo == null
                  ? null
                  : SnackBarAction(label: l.undo, onPressed: undo),
        ),
      );
  }

  Future<void> _toggle(Task task) async {
    final wasOpen = !task.done;
    final saved = await _vm.toggle(task);
    if (saved && wasOpen && mounted) {
      _snack(
        AppLocalizations.of(context).taskCompleted(task.title),
        undo: () => _vm.save(task),
      );
    }
  }

  Future<void> _delete(Task task) async {
    await _vm.delete(task);
    if (!mounted) return;
    _snack(
      AppLocalizations.of(context).taskDeleted(task.title),
      undo: () => _vm.undoDelete(task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskListViewModel>();
    final padding = MediaQuery.paddingOf(context);
    final Widget body;
    if (vm.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.loadError != null) {
      body = SafeArea(
        child: StorageErrorView(error: vm.loadError!, onRetry: vm.load),
      );
    } else {
      body = _TaskList(
        vm: vm,
        top: padding.top + 8 + 60 + RodSpace.lg,
        bottom: padding.bottom + 120,
        onToggle: _toggle,
        onDelete: _delete,
      );
    }
    final ready = !vm.isLoading && vm.loadError == null;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: GlowBackdrop()),
          Positioned.fill(child: body),
          if (ready) ...[
            Positioned(
              left: 18,
              right: 18,
              top: padding.top + 8,
              child: const _HomeBar(),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: padding.bottom + 16,
              child: QuickAddBar(onTap: () => showQuickAddSheet(context)),
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeBar extends StatelessWidget {
  const _HomeBar();

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    return Glass(
      blur: true,
      radius: RodRadius.xxl,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(RodRadius.sm),
              ),
              child: Icon(Icons.check_rounded, size: 18, color: c.onAccent),
            ),
            const SizedBox(width: RodSpace.md),
            Semantics(
              header: true,
              child: Text(
                AppLocalizations.of(context).appTitle,
                style: context.text.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.vm,
    required this.top,
    required this.bottom,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskListViewModel vm;
  final double top, bottom;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    final today = vm.today;
    final open = vm.openTasks;
    final done = vm.completedTasks;
    final total = vm.tasks.length;

    Widget row(Task t) => Padding(
      key: ValueKey(t.id),
      padding: const EdgeInsets.only(bottom: RodSpace.md),
      child: SwipeToAct(
        itemKey: ValueKey('swipe-${t.id}'),
        done: t.done,
        onToggle: () => onToggle(t),
        onDelete: () => onDelete(t),
        child: TaskRow(task: t, today: today, onToggle: () => onToggle(t)),
      ),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(18, top, 18, bottom),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(l.allTasksTitle, style: context.text.displaySmall),
              ),
              const SizedBox(height: 4),
              Text(
                l.headerSubtitle(longDate(context, today), open.length),
                style: context.text.bodyMedium!.copyWith(
                  color: c.textSecondary,
                ),
              ),
              if (total > 0) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: done.length / total,
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: RodSpace.md),
                    Text(
                      l.progressLabel(done.length, total),
                      style: context.text.labelMedium!.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: RodSpace.xxl),
        if (total == 0)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: EmptyState(title: l.emptyTitle, body: l.emptyBody),
          ),
        ...open.map(row),
        if (done.isNotEmpty) ...[
          const SizedBox(height: RodSpace.sm),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, RodSpace.md),
            child: Text(
              l.completedSection(done.length).toUpperCase(),
              style: context.text.labelSmall!.copyWith(color: c.textSecondary),
            ),
          ),
          ...done.map(row),
        ],
      ],
    );
  }
}
