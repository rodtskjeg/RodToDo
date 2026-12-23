import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/widgets/rod_checkbox.dart';

import 'fakes/fake_task_repository.dart';

final now = DateTime(2026, 12, 22, 9);

Task task(
  int id,
  String title, {
  bool done = false,
  DateTime? due,
  bool high = false,
}) => Task(
  id: id,
  title: title,
  done: done,
  dueDate: due,
  priority: high ? Priority.high : Priority.none,
  createdAt: DateTime(2026, 12, 1),
  sortOrder: id,
);

final sample = [
  task(1, 'Call the dentist', due: DateTime(2026, 12, 21), high: true),
  task(2, 'Pay the electricity bill', due: DateTime(2026, 12, 22)),
  task(3, 'Water the plants', done: true),
];

Finder checkboxFor(String label) =>
    find.byWidgetPredicate((w) => w is RodCheckbox && w.semanticLabel == label);

void main() {
  late FakeTaskRepository repo;

  Future<void> start(
    WidgetTester tester, {
    List<Task> tasks = const [],
    Locale? locale,
  }) async {
    repo = FakeTaskRepository(tasks);
    await tester.pumpWidget(
      RodToDoApp(repository: repo, clock: () => now, locale: locale),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addViaSheet(WidgetTester tester, String text) async {
    await tester.tap(find.bySemanticsLabel('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();
  }

  group('list', () {
    testWidgets('opens on Today with an empty state', (tester) async {
      await start(tester);
      expect(find.text('RodToDo'), findsOneWidget);
      expect(find.text('Nothing due today'), findsOneWidget);
    });

    testWidgets('All splits open and completed tasks', (tester) async {
      await start(tester, tasks: sample);
      await tester.tap(find.text('Lists'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All tasks'));
      await tester.pumpAndSettle();
      expect(find.text('All tasks'), findsWidgets);
      expect(find.text('COMPLETED · 1'), findsOneWidget);
      expect(find.text('1 of 3 done'), findsOneWidget);
    });

    testWidgets('shows overdue and priority with words, not colour only', (
      tester,
    ) async {
      await start(tester, tasks: sample);
      expect(find.text('Overdue · Yesterday'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
    });
  });

  group('add', () {
    testWidgets('adds a task from the quick-add sheet', (tester) async {
      await start(tester);
      await addViaSheet(tester, 'Buy milk');
      expect(repo.tasks.single.title, 'Buy milk');
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('keeps the sheet open for an empty title', (tester) async {
      await start(tester);
      await addViaSheet(tester, '   ');
      expect(repo.tasks, isEmpty);
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });

  group('complete and delete', () {
    testWidgets('checkbox completes a task and Undo reopens it', (
      tester,
    ) async {
      await start(tester, tasks: sample);
      await tester.tap(checkboxFor('Mark “Call the dentist” as done'));
      await tester.pumpAndSettle();
      expect(repo.tasks.first.done, isTrue);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(repo.tasks.first.done, isFalse);
    });

    testWidgets('swipe left deletes and Undo restores', (tester) async {
      await start(tester, tasks: sample);
      await tester.drag(
        find.text('Pay the electricity bill'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
      expect(repo.tasks.any((t) => t.id == 2), isFalse);
      expect(find.text('“Pay the electricity bill” deleted'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(repo.tasks.any((t) => t.id == 2), isTrue);
    });

    testWidgets('swipe right completes', (tester) async {
      await start(tester, tasks: sample);
      await tester.drag(
        find.text('Pay the electricity bill'),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();
      expect(repo.tasks.firstWhere((t) => t.id == 2).done, isTrue);
    });
  });

  group('errors', () {
    testWidgets('a failed save shows a snackbar and reverts', (tester) async {
      await start(tester, tasks: sample);
      repo.failNext = true;
      await tester.tap(checkboxFor('Mark “Call the dentist” as done'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t save. Please try again.'), findsOneWidget);
      expect(repo.tasks.first.done, isFalse);
    });

    testWidgets('a broken storage shows the error screen', (tester) async {
      repo = FakeTaskRepository()..failNext = true;
      await tester.pumpWidget(RodToDoApp(repository: repo, clock: () => now));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t open your tasks'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing due today'), findsOneWidget);
    });
  });

  group('accessibility', () {
    for (final dark in [false, true]) {
      testWidgets('meets tap target, label and contrast guidelines '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final handle = tester.ensureSemantics();
        await start(tester, tasks: sample);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('200% text: long titles wrap, nothing overflows', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await start(
        tester,
        tasks: [
          ...sample,
          task(
            4,
            'Write the migration test for the old storage before switching',
            due: DateTime(2026, 12, 23),
            high: true,
          ),
        ],
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('Add task'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('languages', () {
    testWidgets('German strings fit', (tester) async {
      await start(tester, tasks: sample, locale: const Locale('de'));
      expect(find.text('Überfällig · Gestern'), findsOneWidget);
      await tester.tap(find.text('Listen'));
      await tester.pumpAndSettle();
      expect(find.text('Alle Aufgaben'), findsOneWidget);
      await tester.tap(find.text('Demnächst'));
      await tester.pumpAndSettle();
      expect(find.text('Nichts geplant'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Russian strings render with plural forms', (tester) async {
      await start(tester, tasks: sample, locale: const Locale('ru'));
      expect(find.textContaining('2 открыты'), findsOneWidget);
      await tester.tap(find.text('Списки'));
      await tester.pumpAndSettle();
      expect(find.text('Все задачи'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
