import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/repositories/task_repository.dart';
import 'data/settings_store.dart';
import 'l10n/app_localizations.dart';
import 'ui/settings/settings_controller.dart';
import 'ui/tasks/home_screen.dart';
import 'ui/tasks/task_list_view_model.dart';
import 'ui/theme/app_theme.dart';

class RodToDoApp extends StatelessWidget {
  RodToDoApp({
    super.key,
    required this.repository,
    SettingsController? settings,
    this.clock,
    this.locale,
  }) : settings = settings ?? SettingsController(MemorySettingsStore());

  final TaskRepository repository;
  final SettingsController settings;

  /// Overrides "now" in tests.
  final DateTime Function()? clock;

  /// Overrides the language in tests (wins over the settings).
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => TaskListViewModel(repository, clock: clock)..load(),
        ),
      ],
      child: Consumer<SettingsController>(
        builder: (context, s, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: s.themeMode,
          locale: locale ?? s.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
