import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_config.dart';
import 'data/repositories/task_repository.dart';
import 'data/reminder_scheduler.dart';
import 'data/settings_store.dart';
import 'l10n/app_localizations.dart';
import 'ui/core/reminder_sync.dart';
import 'ui/settings/settings_controller.dart';
import 'ui/tasks/home_screen.dart';
import 'ui/tasks/task_list_view_model.dart';
import 'ui/theme/app_theme.dart';

class RodToDoApp extends StatelessWidget {
  RodToDoApp({
    super.key,
    required this.repository,
    SettingsController? settings,
    this.config = const AppConfig(),
    ReminderScheduler reminders = const NoReminders(),
    this.clock,
    this.locale,
  }) : settings = settings ?? SettingsController(MemorySettingsStore()),
       reminders = config.reminders ? reminders : const NoReminders();

  final TaskRepository repository;
  final SettingsController settings;

  final AppConfig config;
  final ReminderScheduler reminders;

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
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => TaskListViewModel(repository, clock: clock)..load(),
        ),
      ],
      child: _KeepCurrent(
        child: Consumer<SettingsController>(
          builder: (context, s, _) => MaterialApp(
            title: config.name,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(config.lightAccent),
            darkTheme: AppTheme.dark(config.darkAccent),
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

/// Keeps notifications in step with the tasks, and refreshes both when the
/// user returns: the day or the time zone may have changed.
class _KeepCurrent extends StatefulWidget {
  const _KeepCurrent({required this.child});
  final Widget child;

  @override
  State<_KeepCurrent> createState() => _KeepCurrentState();
}

class _KeepCurrentState extends State<_KeepCurrent> {
  late final TaskListViewModel _vm = context.read<TaskListViewModel>();
  late final ReminderSync _sync = ReminderSync(
    _vm,
    context.read<ReminderScheduler>(),
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _sync.restart();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _vm.refresh();
        _sync.restart();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _sync.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
