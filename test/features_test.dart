import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/data/settings_store.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/settings/settings_controller.dart';
import 'package:to_do_app/ui/settings/settings_screen.dart';
import 'package:to_do_app/ui/tasks/home_screen.dart';
import 'package:to_do_app/ui/tasks/task_list_view_model.dart';
import 'package:to_do_app/ui/widgets/rod_chip.dart';

import 'fakes/fake_task_repository.dart';

final now = DateTime(2026, 12, 22, 9);

Task task(
  int id,
  String title, {
  bool done = false,
  int? dueIn,
  bool high = false,
}) => Task(
  id: id,
  title: title,
  done: done,
  dueDate: dueIn == null ? null : DateTime(2026, 12, 22 + dueIn),
  priority: high ? Priority.high : Priority.none,
  createdAt: DateTime(2026, 12, 1),
  sortOrder: id,
);

void main() {
  late FakeTaskRepository repo;
  late SettingsController settings;

  Future<void> start(WidgetTester tester, List<Task> tasks) async {
    repo = FakeTaskRepository(tasks);
    settings = SettingsController(MemorySettingsStore());
    await tester.pumpWidget(
      RodToDoApp(repository: repo, settings: settings, clock: () => now),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openView(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  group('views', () {
    testWidgets('Upcoming groups tasks by day', (tester) async {
      await start(tester, [
        task(1, 'Write the migration test', dueIn: 1),
        task(2, 'Book a train', dueIn: 3),
        task(3, 'Today thing', dueIn: 0),
      ]);
      await openView(tester, 'Upcoming');
      expect(find.text('2 tasks planned'), findsOneWidget);
      expect(find.text('TOMORROW · WED, DEC 23'), findsOneWidget);
      expect(find.text('FRI, DEC 25'), findsOneWidget);
      expect(find.text('Today thing'), findsNothing);
    });

    testWidgets('quick-add uses the current view for the date', (tester) async {
      await start(tester, []);
      await openView(tester, 'Upcoming');
      await tester.tap(find.bySemanticsLabel('Add task'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(RodChip, 'Tomorrow'), findsOneWidget);
      await tester.tap(find.widgetWithText(RodChip, 'Priority'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('High'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Plan the trip');
      await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
      await tester.pumpAndSettle();

      final t = repo.tasks.single;
      expect(t.dueDate, DateTime(2026, 12, 23));
      expect(t.priority, Priority.high);
      expect(find.text('Plan the trip'), findsOneWidget);
    });

    testWidgets('date chip offers No date', (tester) async {
      await start(tester, []);
      await tester.tap(find.bySemanticsLabel('Add task'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(RodChip, 'Today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No date'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(RodChip, 'Date'), findsOneWidget);
    });
  });

  group('edit', () {
    testWidgets('changes save automatically', (tester) async {
      await start(tester, [task(1, 'Call the dentist', dueIn: 0)]);
      await tester.tap(find.text('Call the dentist'));
      await tester.pumpAndSettle();
      expect(find.text('Edit task'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        'Call the dentist at 9',
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(repo.tasks.single.title, 'Call the dentist at 9');

      await tester.tap(find.text('Priority'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('High'));
      await tester.pumpAndSettle();
      expect(repo.tasks.single.priority, Priority.high);

      await tester.ensureVisible(find.text('Mark as done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as done'));
      await tester.pumpAndSettle();
      expect(repo.tasks.single.done, isTrue);
    });

    testWidgets('an empty title shows an error and is not saved', (
      tester,
    ) async {
      await start(tester, [task(1, 'Call the dentist', dueIn: 0)]);
      await tester.tap(find.text('Call the dentist'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '  ');
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Give the task a title'), findsOneWidget);
      expect(repo.tasks.single.title, 'Call the dentist');
    });

    testWidgets('delete from the edit screen offers Undo', (tester) async {
      await start(tester, [task(1, 'Call the dentist', dueIn: 0)]);
      await tester.tap(find.text('Call the dentist'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete task'));
      await tester.pumpAndSettle();
      expect(repo.tasks, isEmpty);
      expect(find.text('“Call the dentist” deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(repo.tasks, hasLength(1));
    });
  });

  group('menu and order', () {
    testWidgets('long-press menu in Today deletes', (tester) async {
      await start(tester, [task(1, 'Call the dentist', dueIn: 0)]);
      await tester.longPress(find.text('Call the dentist'));
      await tester.pumpAndSettle();
      expect(find.text('Set due date'), findsOneWidget);
      expect(find.text('Move up'), findsNothing, reason: 'only in All');
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(repo.tasks, isEmpty);
    });

    testWidgets('in All, press and hold without moving opens the menu; '
        'Move down reorders', (tester) async {
      await start(tester, [task(1, 'a'), task(2, 'b'), task(3, 'c')]);
      await openView(tester, 'Lists');
      await openView(tester, 'All tasks');
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('a')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Move down'), findsOneWidget);
      await tester.tap(find.text('Move down'));
      await tester.pumpAndSettle();
      final open = (await repo.fetchAll()).map((t) => t.title).toList();
      expect(open, ['b', 'a', 'c']);
    });

    testWidgets('in All, drag reorders', (tester) async {
      await start(tester, [task(1, 'a'), task(2, 'b'), task(3, 'c')]);
      await openView(tester, 'Lists');
      await openView(tester, 'All tasks');
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('a')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(
        const Offset(0, 160),
        timeStamp: const Duration(milliseconds: 100),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      final open = (await repo.fetchAll()).map((t) => t.title).toList();
      expect(open.first, isNot('a'));
      expect(find.text('Move down'), findsNothing);
    });

    testWidgets('Clear removes completed tasks with Undo', (tester) async {
      await start(tester, [
        task(1, 'a'),
        task(2, 'b', done: true),
        task(3, 'c', done: true),
      ]);
      await openView(tester, 'Lists');
      await openView(tester, 'All tasks');
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(repo.tasks.map((t) => t.title), ['a']);
      expect(find.text('2 completed tasks cleared'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(repo.tasks, hasLength(3));
    });
  });

  group('settings', () {
    testWidgets('theme and language apply at once', (tester) async {
      await start(tester, []);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('APPEARANCE'), findsOneWidget);

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(settings.themeMode, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
        Brightness.dark,
      );

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();
      expect(find.text('Einstellungen'), findsOneWidget);
    });

    testWidgets('import asks first, then replaces the tasks', (tester) async {
      await start(tester, [task(1, 'old')]);
      final vm = tester
          .element(find.byType(HomeScreen))
          .read<TaskListViewModel>();
      final json = TaskListViewModel(
        FakeTaskRepository([task(5, 'from file'), task(6, 'also from file')]),
      );
      await json.load();
      final exported = json.exportJson();

      final ctx = tester.element(find.byType(HomeScreen));
      final future = confirmAndImport(ctx, vm, exported);
      await tester.pumpAndSettle();
      expect(find.text('Replace your tasks?'), findsOneWidget);
      expect(
        find.text(
          'This replaces your 1 tasks and all lists with 2 tasks from the file.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Replace'));
      await tester.pumpAndSettle();
      await future;
      expect(repo.tasks.map((t) => t.title), ['from file', 'also from file']);
      expect(find.text('2 tasks imported'), findsOneWidget);
    });

    testWidgets('import rejects a foreign file', (tester) async {
      await start(tester, [task(1, 'old')]);
      final ctx = tester.element(find.byType(HomeScreen));
      final vm = ctx.read<TaskListViewModel>();
      await confirmAndImport(ctx, vm, '{"hello": 1}');
      await tester.pumpAndSettle();
      expect(find.text('This file is not a RodToDo export.'), findsOneWidget);
      expect(repo.tasks.single.title, 'old');
    });
  });

  group('accessibility of new screens', () {
    for (final dark in [false, true]) {
      testWidgets('Upcoming, All, Edit and Settings meet the guidelines '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final handle = tester.ensureSemantics();
        await start(tester, [
          task(1, 'Call the dentist', dueIn: -1, high: true),
          task(2, 'Book a train', dueIn: 2),
          task(3, 'Water the plants', done: true),
        ]);
        Future<void> check() async {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        await openView(tester, 'Upcoming');
        await check();
        await openView(tester, 'Lists');
        await openView(tester, 'All tasks');
        await check();
        await tester.tap(find.text('Call the dentist').last);
        await tester.pumpAndSettle();
        await check();
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await check();
        handle.dispose();
      });
    }
  });
}
