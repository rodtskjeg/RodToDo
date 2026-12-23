import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/demo_data.dart';
import 'data/repositories/drift_task_repository.dart';

/// Run with `--dart-define=DEMO=true` to start with sample tasks.
const _demo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = DriftTaskRepository(AppDatabase());
  if (_demo) {
    try {
      await seedDemoData(repo, DateTime.now());
    } catch (_) {
      // Demo data is optional; the app shows storage errors itself.
    }
  }
  runApp(RodToDoApp(repository: repo));
}
