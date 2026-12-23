import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/demo_data.dart';
import 'data/repositories/drift_task_repository.dart';
import 'data/reminder_scheduler.dart';
import 'data/settings_store.dart';
import 'ui/settings/settings_controller.dart';

/// Run with `--dart-define=DEMO=true` to start with sample tasks.
const _demo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/Inter-LICENSE.txt');
    yield LicenseEntryWithLineBreaks(['Inter'], text);
  });

  final repo = DriftTaskRepository(AppDatabase());
  if (_demo) {
    try {
      await seedDemoData(repo, DateTime.now());
    } catch (_) {
      // Demo data is optional; the app shows storage errors itself.
    }
  }
  final settings = SettingsController(PrefsSettingsStore());
  await settings.load();
  runApp(
    RodToDoApp(
      repository: repo,
      settings: settings,
      reminders: LocalReminders(channelName: 'Reminders'),
    ),
  );
}
