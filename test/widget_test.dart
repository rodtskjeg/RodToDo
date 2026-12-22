import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/main.dart';

import 'fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;

  Future<void> start(WidgetTester tester, [List<Task> tasks = const []]) async {
    repo = FakeTaskRepository(tasks);
    await tester.pumpWidget(RodToDoApp(repository: repo));
    await tester.pumpAndSettle();
  }

  Future<void> openAddDialog(WidgetTester tester) async {
    final fab = find.byType(FloatingActionButton);
    await tester.tap(fab.evaluate().isEmpty ? find.text('Add Task') : fab);
    await tester.pumpAndSettle();
  }

  final sample = [
    Task(
      id: 1,
      title: 'Call the dentist',
      createdAt: DateTime(2026),
      sortOrder: 0,
    ),
  ];

  testWidgets('shows the app name', (tester) async {
    await start(tester);
    expect(find.text('RodToDo'), findsOneWidget);
  });

  testWidgets('adds a task and stores it', (tester) async {
    await start(tester);
    await openAddDialog(tester);
    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsOneWidget);
    expect(repo.tasks.single.title, 'Buy milk');
  });

  testWidgets('rejects an empty task', (tester) async {
    await start(tester);
    await openAddDialog(tester);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.tasks, isEmpty);
  });

  testWidgets('toggling a task saves it', (tester) async {
    await start(tester, sample);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(repo.tasks.single.done, isTrue);
  });

  testWidgets('a failed save shows a snackbar', (tester) async {
    await start(tester, sample);
    repo.failNext = true;
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Could not save. Please try again.'), findsOneWidget);
  });

  testWidgets('a broken storage shows the error screen', (tester) async {
    repo = FakeTaskRepository()..failNext = true;
    await tester.pumpWidget(RodToDoApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('long titles wrap instead of overflowing', (tester) async {
    await start(tester, [
      Task(
        id: 1,
        title: 'A very long task title that will certainly not fit on one line',
        createdAt: DateTime(2026),
        sortOrder: 0,
      ),
    ]);
    expect(tester.takeException(), isNull);
  });
}
