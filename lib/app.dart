import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_config.dart';
import 'data/app_files.dart';
import 'data/home_widget_updater.dart';
import 'data/repositories/task_repository.dart';
import 'data/reminder_scheduler.dart';
import 'data/settings_store.dart';
import 'l10n/app_localizations.dart';
import 'ui/core/reminder_sync.dart';
import 'ui/settings/settings_controller.dart';
import 'ui/tasks/home_screen.dart';
import 'ui/tasks/task_list_view_model.dart';
import 'ui/theme/accents.dart';
import 'ui/theme/app_theme.dart';

class RodToDoApp extends StatelessWidget {
  RodToDoApp({
    super.key,
    required this.repository,
    SettingsController? settings,
    this.config = const AppConfig(),
    ReminderScheduler reminders = const NoReminders(),
    HomeWidgetUpdater? homeWidget,
    this.files,
    this.clock,
    this.locale,
  }) : settings = settings ?? SettingsController(MemorySettingsStore()),
       reminders = config.reminders ? reminders : const NoReminders(),
       homeWidget = config.homeWidget ? homeWidget : null;

  final TaskRepository repository;
  final SettingsController settings;

  final AppConfig config;
  final ReminderScheduler reminders;
  final HomeWidgetUpdater? homeWidget;

  /// Attachments and backups; null switches both off.
  final AppFiles? files;

  /// Overrides "now" in tests.
  final DateTime Function()? clock;

  /// Overrides the language in tests (wins over the settings).
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: config),
        Provider.value(value: reminders),
        Provider.value(value: files),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => TaskListViewModel(repository, clock: clock)..load(),
        ),
      ],
      child: _KeepCurrent(
        homeWidget: homeWidget,
        child: Consumer<SettingsController>(
          builder: (context, s, _) => MaterialApp(
            title: config.name,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(accents[s.accent]?.$1 ?? config.lightAccent),
            darkTheme: AppTheme.dark(
              accents[s.accent]?.$2 ?? config.darkAccent,
            ),
            themeMode: s.themeMode,
            locale: locale ?? s.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
  }
}

/// Keeps notifications, the home-screen widget and the daily backup in step
/// with the tasks. Refreshes when the user returns: the day or the time zone
/// may have changed.
class _KeepCurrent extends StatefulWidget {
  const _KeepCurrent({required this.homeWidget, required this.child});
  final HomeWidgetUpdater? homeWidget;
  final Widget child;

  @override
  State<_KeepCurrent> createState() => _KeepCurrentState();
}

class _KeepCurrentState extends State<_KeepCurrent> {
  late final TaskListViewModel _vm = context.read<TaskListViewModel>();
  late final SettingsController _settings = context.read<SettingsController>();
  late final ReminderSync _sync = ReminderSync(
    _vm,
    context.read<ReminderScheduler>(),
  );
  late final AppLifecycleListener _lifecycle;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _sync.restart();
    _vm.addListener(_onChange);
    _settings.addListener(_updateWidget);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _vm.refresh();
        _sync.restart();
        _backUp();
      },
    );
  }

  void _onChange() {
    if (_vm.isLoading || _vm.loadError != null) return;
    _updateWidget();
    if (!_started) {
      _started = true;
      _backUp(cleanUp: true);
    }
  }

  void _updateWidget() {
    final updater = widget.homeWidget;
    if (updater == null || _vm.isLoading || _vm.loadError != null) return;
    final locale = basicLocaleListResolution([
      _settings.locale ?? WidgetsBinding.instance.platformDispatcher.locale,
    ], AppLocalizations.supportedLocales);
    final l = lookupAppLocalizations(locale);
    updater.update(
      title: l.todayTitle,
      empty: l.widgetEmpty,
      tasks: _vm.widgetTasks,
    );
  }

  /// Once a day. Old files are only removed at the start, when Undo cannot
  /// bring anything back that still needs them.
  Future<void> _backUp({bool cleanUp = false}) async {
    final files = context.read<AppFiles?>();
    if (files == null || _vm.isLoading || _vm.loadError != null) return;
    try {
      if (_vm.tasks.isNotEmpty && !await files.hasBackupOf(_vm.now)) {
        await files.backUp(_vm.exportJson(), _vm.now);
      }
      if (cleanUp) await files.cleanUp(_vm.attachedFiles);
    } catch (e) {
      debugPrint('Backup failed: $e');
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onChange);
    _settings.removeListener(_updateWidget);
    _lifecycle.dispose();
    _sync.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
