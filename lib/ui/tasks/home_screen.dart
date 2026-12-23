import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app_config.dart';
import '../../data/reminder_scheduler.dart';
import '../../domain/view_options.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../find/calendar_screen.dart';
import '../find/search_screen.dart';
import '../lists/all_tasks_screen.dart';
import '../lists/list_screen.dart';
import '../lists/templates_screen.dart';
import '../progress/progress_screen.dart';
import '../lists/lists_view.dart';
import '../settings/settings_controller.dart';
import '../settings/settings_screen.dart';
import '../theme/rod_colors.dart';
import '../widgets/glass.dart';
import '../widgets/glow_backdrop.dart';
import '../widgets/page_header.dart';
import '../widgets/quick_add_bar.dart';
import '../widgets/status_views.dart';
import '../widgets/view_switcher.dart';
import 'quick_add_sheet.dart';
import 'task_actions.dart';
import 'task_list_view_model.dart';

/// Demo only (with `--dart-define=DEMO=true`): opens a screen on start for
/// screenshots. One of: upcoming, lists, list, all, edit, settings, menu.
const _demoScreen = String.fromEnvironment('SCREEN');

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TaskActions<HomeScreen> {
  late final StreamSubscription<int> _opened;

  /// Opens the task of a tapped notification, once tasks are loaded.
  void _openTask(int id) {
    if (vm.isLoading) {
      void retry() {
        if (vm.isLoading) return;
        vm.removeListener(retry);
        if (mounted) _openTask(id);
      }

      vm.addListener(retry);
      return;
    }
    final task = vm.taskById(id);
    if (task != null) editTask(task);
  }

  @override
  void initState() {
    super.initState();
    _opened = context.read<ReminderScheduler>().opened.listen(_openTask);
    if (_demoScreen.isNotEmpty) vm.addListener(_openDemoScreen);
  }

  void _openDemoScreen() {
    if (vm.isLoading || vm.tasks.isEmpty) return;
    vm.removeListener(_openDemoScreen);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = vm.todayOpen.firstOrNull ?? vm.tasks.first;
      switch (_demoScreen) {
        case 'upcoming':
          vm.view = TaskView.upcoming;
        case 'all':
          vm.view = TaskView.lists;
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AllTasksScreen()),
          );
        case 'list':
          final lists = vm.allLists;
          if (lists.isEmpty) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ListScreen(
                listId: lists
                    .firstWhere(
                      (x) => x.parentId != null,
                      orElse: () => lists.first,
                    )
                    .id,
              ),
            ),
          );
        case 'lists':
          vm.view = TaskView.lists;
        case 'edit':
          // One with sub-tasks shows the most.
          editTask(
            vm.tasks.firstWhere(
              (t) => vm.subtasksOf(t.id).isNotEmpty,
              orElse: () => first,
            ),
          );
        case 'search':
          _open(const SearchScreen());
        case 'progress':
          _open(const ProgressScreen());
        case 'templates':
          _open(const TemplatesScreen());
        case 'calendar':
          _open(const CalendarScreen());
        case 'board':
          final id = vm.listTree
              .firstWhere((n) => vm.sectionsOf(n.list.id).isNotEmpty)
              .list
              .id;
          context.read<SettingsController>().setView(
            'list-$id',
            const ViewOptions(board: true),
          );
          _open(ListScreen(listId: id));
        case 'settings':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          );
        case 'menu':
          menuFromKey(first);
      }
    });
  }

  @override
  void dispose() {
    _opened.cancel();
    vm.removeListener(_openDemoScreen);
    super.dispose();
  }

  List<Widget> _todaySlivers(TaskListViewModel vm) {
    final open = vm.todayOpen, done = vm.todayDone;
    return [
      SliverToBoxAdapter(
        child: PageHeader(
          title: l10n.todayTitle,
          subtitle: l10n.headerSubtitle(
            longDate(context, vm.today),
            open.length,
          ),
          progress: (done.length, open.length + done.length),
          action: context.config.progress
              ? IconButton(
                  tooltip: l10n.progressTitle,
                  icon: Icon(Icons.insights_rounded, color: context.rod.icon),
                  onPressed: () => _open(const ProgressScreen()),
                )
              : null,
        ),
      ),
      _switcherSliver(vm),
      if (open.isEmpty && done.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            title: l10n.emptyTodayTitle,
            body: l10n.emptyTodayBody,
          ),
        ),
      SliverList.list(children: taskRows(open)),
      if (done.isNotEmpty) ...[
        SliverToBoxAdapter(child: Overline(l10n.completedSection(done.length))),
        SliverList.list(children: taskRows(done)),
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
          ? '${l10n.dueTomorrow} · $full'
          : full;
    }

    return [
      SliverToBoxAdapter(
        child: PageHeader(
          title: l10n.upcomingTitle,
          subtitle: l10n.upcomingSubtitle(count),
          action: IconButton(
            tooltip: l10n.calendarTitle,
            icon: Icon(Icons.calendar_month_outlined, color: context.rod.icon),
            onPressed: () => _open(const CalendarScreen()),
          ),
        ),
      ),
      _switcherSliver(vm),
      if (groups.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            title: l10n.emptyUpcomingTitle,
            body: l10n.emptyUpcomingBody,
          ),
        ),
      for (final g in groups) ...[
        SliverToBoxAdapter(child: Overline(groupLabel(g.day))),
        SliverList.list(children: taskRows(g.tasks)),
      ],
    ];
  }

  List<Widget> _listsSlivers(TaskListViewModel vm) => [
    SliverToBoxAdapter(
      child: PageHeader(
        title: l10n.listsTitle,
        subtitle: l10n.listsSubtitle(vm.openTasks.length, vm.listTree.length),
      ),
    ),
    _switcherSliver(vm),
    SliverToBoxAdapter(child: ListsView(vm: vm)),
  ];

  void _open(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  /// New tasks land in the view the user is looking at.
  void _quickAdd() {
    final t = vm.today;
    showQuickAddSheet(
      context,
      date: switch (vm.view) {
        TaskView.today => t,
        TaskView.upcoming => DateTime(t.year, t.month, t.day + 1),
        TaskView.lists => null,
      },
    );
  }

  Widget _switcherSliver(TaskListViewModel vm) => SliverPadding(
    padding: const EdgeInsets.only(top: RodSpace.xxl, bottom: RodSpace.lg),
    sliver: SliverToBoxAdapter(
      child: ViewSwitcher<TaskView>(
        values: TaskView.values,
        labels: [l10n.viewToday, l10n.viewUpcoming, l10n.viewLists],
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
              padding.bottom + (selecting ? 160 : 120),
            ),
            sliver: SliverMainAxisGroup(
              slivers: switch (vm.view) {
                TaskView.today => _todaySlivers(vm),
                TaskView.upcoming => _upcomingSlivers(vm),
                TaskView.lists => _listsSlivers(vm),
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
                onSearch: () => _open(const SearchScreen()),
                onSettings: () => _open(const SettingsScreen()),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: padding.bottom + 16,
              child: selectionBar() ?? QuickAddBar(onTap: _quickAdd),
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeBar extends StatelessWidget {
  const _HomeBar({required this.onSearch, required this.onSettings});

  final VoidCallback onSearch, onSettings;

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
              child: Text(context.config.name, style: context.text.titleMedium),
            ),
          ),
          IconButton(
            tooltip: l.searchTitle,
            onPressed: onSearch,
            icon: Icon(Icons.search_rounded, color: c.icon),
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
