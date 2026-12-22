import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/repositories/task_repository.dart';
import 'l10n/app_localizations.dart';
import 'ui/tasks/home_screen.dart';
import 'ui/tasks/task_list_view_model.dart';
import 'ui/theme/app_theme.dart';

class RodToDoApp extends StatelessWidget {
  const RodToDoApp({
    super.key,
    required this.repository,
    this.clock,
    this.locale,
  });

  final TaskRepository repository;

  /// Overrides "now" in tests.
  final DateTime Function()? clock;

  /// Overrides the device language in tests.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskListViewModel(repository, clock: clock)..load(),
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
  }
}
