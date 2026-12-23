import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/db/app_database.dart';
import 'data/repositories/drift_task_repository.dart';
import 'data/repositories/task_repository.dart';
import 'pages/home_page.dart';
import 'ui/tasks/task_list_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = DriftTaskRepository(AppDatabase());
  runApp(RodToDoApp(repository: repo));
}

class RodToDoApp extends StatelessWidget {
  const RodToDoApp({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskListViewModel(repository)..load(),
      child: MaterialApp(
        title: 'RodToDo',
        home: const HomePage(),
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.blue,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.yellow,
            titleTextStyle: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
