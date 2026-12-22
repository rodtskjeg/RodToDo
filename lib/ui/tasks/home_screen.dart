import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../settings/settings_screen.dart';
import '../theme/rod_colors.dart';
import '../widgets/glass.dart';
import '../widgets/glow_backdrop.dart';
import '../widgets/options_sheet.dart';
import '../widgets/quick_add_bar.dart';
import '../widgets/status_views.dart';
import '../widgets/swipe_to_act.dart';
import '../widgets/task_row.dart';
import '../widgets/view_switcher.dart';
import 'edit_task_screen.dart';
import 'quick_add_sheet.dart';
import 'task_list_view_model.dart';

enum _MenuAction { edit, setDue, moveUp, moveDown, delete }

/// Demo only (with `--dart-define=DEMO=true`): opens a screen on start for
/// screenshots. One of: upcoming, all, edit, settings, menu.
const _demoScreen = String.fromEnvironment('SCREEN');

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TaskListViewModel _vm = context.read<TaskListViewModel>();
  final _rowKeys = <int, GlobalKey>{};
  int? _dragFrom;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_showErrors);
    if (_demoScreen.isNotEmpty) _vm.addListener(_openDemoScreen);
  }

  void _openDemoScreen() {
    if (_vm.isLoading || _vm.tasks.isEmpty) return;
    _vm.removeListener(_openDemoScreen);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = _vm.todayOpen.firstOrNull ?? _vm.tasks.first;
      switch (_demoScreen) {
        case 'upcoming':
          _vm.view = TaskView.upcoming;
        case 'all':
          _vm.view = TaskView.all;
        case 'edit':
          _edit(first);
        case 'settings':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          );
        case 'menu':
          _menuFromKey(first);
      }
    });
  }

  @override
  void dispose() {
    _vm.removeListener(_showErrors);
    _vm.removeListener(_openDemoScreen);
    super.dispose();
  }

  AppLocalizations get _l => AppLocalizations.of(context);

  void _showErrors() {
    if (_vm.takeError() == TaskError.saveFailed && mounted) {
      _snack(_l.saveFailed);
    }
  }

  void _snack(String text, {VoidCallback? undo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 5),
          action: undo == null
              ? null
              : SnackBarAction(label: _l.undo, onPressed: undo),
        ),
      );
  }

  // ---- actions -----------------------------------------------------------

  Future<void> _toggle(Task task) async {
    HapticFeedback.lightImpact();
    final wasOpen = !task.done;
    final saved = await _vm.toggle(task);
    if (saved && wasOpen && mounted) {
      _snack(_l.taskCompleted(task.title), undo: () => _vm.save(task));
    }
  }

  Future<void> _delete(Task task) async {
    await _vm.delete(task);
    if (mounted) {
      _snack(_l.taskDeleted(task.title), undo: () => _vm.undoDelete(task));
    }
  }

  Future<void> _edit(Task task) async {
    final result = await Navigator.of(context).push<TaskDeleted>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: _vm,
          child: EditTaskScreen(task: task),
        ),
      ),
    );
    if (result != null && mounted) {
      _snack(
        _l.taskDeleted(result.task.title),
        undo: () => _vm.undoDelete(result.task),
      );
    }
  }

  Future<void> _setDue(Task task) async {
    final (changed, date) = await pickDueDate(
      context,
      today: _vm.today,
      current: task.dueDate,
    );
    if (changed) await _vm.save(task.copyWith(dueDate: () => date));
  }

  Future<void> _clearCompleted() async {
    final removed = await _vm.clearCompleted();
    if (removed.isNotEmpty && mounted) {
      _snack(
        _l.completedCleared(removed.length),
        undo: () => _vm.undoClear(removed),
      );
    }
  }

  bool _canMove(Task t, int delta) {
    if (_vm.view != TaskView.all || t.done) return false;
    final open = _vm.openTasks;
    final i = open.indexWhere((x) => x.id == t.id);
    return i + delta >= 0 && i + delta < open.length;
  }

  Future<void> _showMenu(Task task, Rect rect) async {
    HapticFeedback.mediumImpact();
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final c = context.rod;
    PopupMenuItem<_MenuAction> item(
      _MenuAction a,
      IconData icon,
      String label, {
      bool danger = false,
    }) => PopupMenuItem(
      value: a,
      height: 48,
      child: Row(
        children: [
          Icon(icon, size: 20, color: danger ? c.danger : c.icon),
          const SizedBox(width: RodSpace.md),
          Text(label, style: danger ? TextStyle(color: c.danger) : null),
        ],
      ),
    );
    final action = await showMenu<_MenuAction>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(rect.right - 240, rect.bottom + 8, 240, 0),
        Offset.zero & overlay.size,
      ),
      constraints: const BoxConstraints(minWidth: 240),
      items: [
        item(_MenuAction.edit, Icons.edit_outlined, _l.menuEdit),
        item(_MenuAction.setDue, Icons.event_outlined, _l.menuSetDue),
        if (_canMove(task, -1))
          item(_MenuAction.moveUp, Icons.arrow_upward_rounded, _l.menuMoveUp),
        if (_canMove(task, 1))
          item(
            _MenuAction.moveDown,
            Icons.arrow_downward_rounded,
            _l.menuMoveDown,
          ),
        item(
          _MenuAction.delete,
          Icons.delete_outline_rounded,
          _l.swipeDelete,
          danger: true,
        ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MenuAction.edit:
        await _edit(task);
      case _MenuAction.setDue:
        await _setDue(task);
      case _MenuAction.moveUp:
        await _vm.move(task, -1);
      case _MenuAction.moveDown:
        await _vm.move(task, 1);
      case _MenuAction.delete:
        await _delete(task);
    }
  }

  void _menuFromKey(Task task) {
    final box =
        _rowKeys[task.id]?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _showMenu(task, box.localToGlobal(Offset.zero) & box.size);
  }

  // ---- building ----------------------------------------------------------

  Widget _row(Task t, {required bool longPressMenu}) {
    final key = _rowKeys.putIfAbsent(t.id, GlobalKey.new);
    return Padding(
      padding: const EdgeInsets.only(bottom: RodSpace.md),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: _l.menuEdit): () => _edit(t),
          CustomSemanticsAction(label: _l.menuSetDue): () => _setDue(t),
          if (_canMove(t, -1))
            CustomSemanticsAction(label: _l.menuMoveUp): () => _vm.move(t, -1),
          if (_canMove(t, 1))
            CustomSemanticsAction(label: _l.menuMoveDown): () => _vm.move(t, 1),
          CustomSemanticsAction(label: _l.swipeDelete): () => _delete(t),
        },
        child: SwipeToAct(
          itemKey: ValueKey('swipe-${t.id}'),
          done: t.done,
          onToggle: () => _toggle(t),
          onDelete: () => _delete(t),
          child: TaskRow(
            key: key,
            task: t,
            today: _vm.today,
            onToggle: () => _toggle(t),
            onTap: () => _edit(t),
            onLongPress: longPressMenu ? (rect) => _showMenu(t, rect) : null,
          ),
        ),
      ),
    );
  }

  List<Widget> _rows(List<Task> tasks) => [
    for (final t in tasks)
      KeyedSubtree(key: ValueKey(t.id), child: _row(t, longPressMenu: true)),
  ];

  Widget _overline(String text, {Widget? trailing}) {
    final c = context.rod;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, RodSpace.sm, 0, RodSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text.toUpperCase(),
                style: context.text.labelSmall!.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _header(String title, String subtitle, {(int, int)? progress}) {
    final c = context.rod;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: context.text.displaySmall),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
          ),
          if (progress != null && progress.$2 > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progress.$1 / progress.$2,
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: RodSpace.md),
                Text(
                  _l.progressLabel(progress.$1, progress.$2),
                  style: context.text.labelMedium!.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _todaySlivers(TaskListViewModel vm) {
    final open = vm.todayOpen, done = vm.todayDone;
    return [
      SliverToBoxAdapter(
        child: _header(
          _l.todayTitle,
          _l.headerSubtitle(longDate(context, vm.today), open.length),
          progress: (done.length, open.length + done.length),
        ),
      ),
      _switcherSliver(vm),
      if (open.isEmpty && done.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(title: _l.emptyTodayTitle, body: _l.emptyTodayBody),
        ),
      SliverList.list(children: _rows(open)),
      if (done.isNotEmpty) ...[
        SliverToBoxAdapter(child: _overline(_l.completedSection(done.length))),
        SliverList.list(children: _rows(done)),
      ],
    ];
  }

  List<Widget> _upcomingSlivers(TaskListViewModel vm) {
    final groups = vm.upcoming;
    final count = groups.fold(0, (n, g) => n + g.tasks.length);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String groupLabel(DateTime day) {
      final full = DateFormat.MMMEd(locale).format(day);
      return daysBetween(vm.today, day) == 1
          ? '${_l.dueTomorrow} · $full'
          : full;
    }

    return [
      SliverToBoxAdapter(
        child: _header(_l.upcomingTitle, _l.upcomingSubtitle(count)),
      ),
      _switcherSliver(vm),
      if (groups.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            title: _l.emptyUpcomingTitle,
            body: _l.emptyUpcomingBody,
          ),
        ),
      for (final g in groups) ...[
        SliverToBoxAdapter(child: _overline(groupLabel(g.day))),
        SliverList.list(children: _rows(g.tasks)),
      ],
    ];
  }

  List<Widget> _allSlivers(TaskListViewModel vm) {
    final open = vm.openTasks, done = vm.completedTasks;
    return [
      SliverToBoxAdapter(
        child: _header(
          _l.allTasksTitle,
          _l.allSubtitle(open.length),
          progress: (done.length, open.length + done.length),
        ),
      ),
      _switcherSliver(vm),
      if (open.isEmpty && done.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(title: _l.emptyTitle, body: _l.emptyBody),
        ),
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
              if (mounted) _menuFromKey(task);
            });
          }
        },
        onReorderItem: (from, to) => _vm.reorderOpen(from, to),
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
          child: _row(open[i], longPressMenu: false),
        ),
      ),
      if (done.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: _overline(
            _l.completedSection(done.length),
            trailing: TextButton(
              onPressed: _clearCompleted,
              child: Text(_l.clearCompleted),
            ),
          ),
        ),
        SliverList.list(children: _rows(done)),
      ],
    ];
  }

  Widget _switcherSliver(TaskListViewModel vm) => SliverPadding(
    padding: const EdgeInsets.only(top: RodSpace.xxl, bottom: RodSpace.lg),
    sliver: SliverToBoxAdapter(
      child: ViewSwitcher<TaskView>(
        values: TaskView.values,
        labels: [_l.viewToday, _l.viewUpcoming, _l.viewAll],
        selected: vm.view,
        onChanged: (v) => vm.view = v,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskListViewModel>();
    final padding = MediaQuery.paddingOf(context);
    final ready = !vm.isLoading && vm.loadError == null;
    final Widget body;
    if (vm.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.loadError != null) {
      body = SafeArea(
        child: StorageErrorView(error: vm.loadError!, onRetry: vm.load),
      );
    } else {
      body = CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              18,
              padding.top + 8 + 60 + RodSpace.lg,
              18,
              padding.bottom + 120,
            ),
            sliver: SliverMainAxisGroup(
              slivers: switch (vm.view) {
                TaskView.today => _todaySlivers(vm),
                TaskView.upcoming => _upcomingSlivers(vm),
                TaskView.all => _allSlivers(vm),
              },
            ),
          ),
        ],
      );
    }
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
              child: _HomeBar(
                onSettings: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                ),
              ),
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
  const _HomeBar({required this.onSettings});

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return Glass(
      blur: true,
      radius: RodRadius.xxl,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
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
          Expanded(
            child: Semantics(
              header: true,
              child: Text(l.appTitle, style: context.text.titleMedium),
            ),
          ),
          IconButton(
            tooltip: l.settingsTooltip,
            onPressed: onSettings,
            icon: Icon(Icons.settings_outlined, color: c.icon),
          ),
        ],
      ),
    );
  }
}
