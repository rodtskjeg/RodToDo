import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/app_config.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/tasks/edit_task_screen.dart';
import 'package:to_do_app/ui/widgets/rod_checkbox.dart';

import 'fakes/fake_reminders.dart';
import 'fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;
  late FakeReminders reminders;
  final today = DateTime(2026, 12, 23);

  Future<void> start(
    WidgetTester tester, {
    List<Task>? tasks,
    Locale locale = const Locale('en'),
    AppConfig config = const AppConfig(),
  }) async {
    repo = FakeTaskRepository(
      tasks ??
          [
            Task(
              id: 1,
              title: 'Water plants',
              createdAt: today,
              sortOrder: 0,
              dueDate: today,
            ),
          ],
    );
    await tester.pumpWidget(
      RodToDoApp(
        repository: repo,
        reminders: reminders,
        config: config,
        clock: () => DateTime(2026, 12, 23, 9),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => reminders = FakeReminders());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  Future<void> type(WidgetTester tester, String text) async {
    await tester.tap(find.bySemanticsLabel('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  Future<void> add(WidgetTester tester) =>
      tap(tester, find.widgetWithText(FilledButton, 'Add task'));

  testWidgets('typed details become fields and a reminder', (tester) async {
    await start(tester);
    await type(tester, 'Call Anna tomorrow at 10 @phone !high for 30 min');
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
    await add(tester);
    final t = repo.tasks.last;
    expect(t.title, 'Call Anna');
    expect((t.dueDate, t.dueTime), (DateTime(2026, 12, 24), 600));
    expect((t.duration, t.priority), (30, Priority.high));
    expect(t.labelIds, hasLength(1));
    expect(t.reminders, {0});
    expect(reminders.asked, 1);
    expect(reminders.planned.last.single.at, DateTime(2026, 12, 24, 10));
  });

  testWidgets('"keep as text" saves the words as typed', (tester) async {
    await start(tester);
    await type(tester, 'Watch The Day After Tomorrow');
    await tapText(tester, 'Keep as text');
    await add(tester);
    final t = repo.tasks.last;
    expect(t.title, 'Watch The Day After Tomorrow');
    expect(t.dueDate, today, reason: 'the day the screen suggested');
  });

  testWidgets('a chip wins over the typed text', (tester) async {
    await start(tester);
    await type(tester, 'Call tomorrow !low');
    await tapText(tester, 'Low');
    await tapText(tester, 'High');
    await add(tester);
    expect(repo.tasks.last.priority, Priority.high);
    expect(repo.tasks.last.title, 'Call');
  });

  testWidgets('smart input can be switched off', (tester) async {
    await start(
      tester,
      config: const AppConfig(smartInput: false, reminders: false),
    );
    await type(tester, 'Call tomorrow at 9');
    await add(tester);
    expect(repo.tasks.last.title, 'Call tomorrow at 9');
  });

  testWidgets('time, repeat and deadline in the edit screen', (tester) async {
    await start(tester);
    await tapText(tester, 'Water plants');
    expect(find.text('Duration'), findsNothing, reason: 'needs a time');
    await tapText(tester, 'Time');
    await tapText(tester, '6:00 PM');
    expect(repo.tasks.single.dueTime, 1080);
    expect(repo.tasks.single.reminders, {0});
    await tapText(tester, 'Reminders');
    await tapText(tester, '1 h before');
    await tapText(tester, 'Done');
    expect(repo.tasks.single.reminders, {0, 60});
    expect(reminders.planned.last, hasLength(2));

    await tapText(tester, 'Repeat');
    await tapText(tester, 'Custom…');
    await tap(tester, find.byTooltip('More'));
    await tapText(tester, 'Mon');
    await tapText(tester, 'Save');
    // The next Monday, since Wednesday does not fit the rule.
    expect(
      repo.tasks.single.repeat,
      const Repeat(every: 2, unit: RepeatUnit.week, weekdays: {1}),
    );
    expect(repo.tasks.single.dueDate, DateTime(2026, 12, 28));

    await tapText(tester, 'Deadline');
    await tapText(tester, 'Tomorrow');
    expect(repo.tasks.single.deadline, DateTime(2026, 12, 24));
  });

  testWidgets('ticking a repeating task moves it on, with undo', (
    tester,
  ) async {
    await start(
      tester,
      tasks: [
        Task(
          id: 1,
          title: 'Water plants',
          createdAt: today,
          sortOrder: 0,
          dueDate: today,
          repeat: const Repeat(unit: RepeatUnit.day),
        ),
      ],
    );
    expect(find.text('Every day'), findsOneWidget);
    await tester.tap(find.byType(RodCheckbox).first);
    await tester.pumpAndSettle();
    expect(repo.tasks.single.dueDate, DateTime(2026, 12, 24));
    expect(find.textContaining('Next: Tomorrow'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repo.tasks.single.dueDate, today);
  });

  testWidgets('missing permission is explained, the task stays', (
    tester,
  ) async {
    reminders.allow = false;
    await start(tester);
    await type(tester, 'Call at 10:00');
    await add(tester);
    expect(repo.tasks.last.reminders, {0});
    expect(find.textContaining('Notifications are off'), findsOneWidget);
  });

  testWidgets('a failing notification service does not break the app', (
    tester,
  ) async {
    reminders.failNext = true;
    await start(tester);
    await type(tester, 'Call at 10:00');
    await add(tester);
    expect(tester.takeException(), isNull);
    expect(reminders.planned.last, hasLength(1), reason: 'tried again');
  });

  testWidgets('tapping a notification opens its task', (tester) async {
    await start(tester);
    reminders.taps.add(1);
    await tester.pumpAndSettle();
    expect(find.byType(EditTaskScreen), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('[${brightness.name}] marked words are readable', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final handle = tester.ensureSemantics();
      await start(tester);
      await type(tester, 'Call tomorrow at 9 {Friday}');
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  }

  for (final code in ['en', 'de', 'ru']) {
    testWidgets('[$code] full details fit at 200% text', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final handle = tester.ensureSemantics();
      await start(
        tester,
        locale: Locale(code),
        tasks: [
          Task(
            id: 1,
            title: 'Task',
            createdAt: today,
            sortOrder: 0,
            dueDate: today,
            dueTime: 600,
            duration: 90,
            deadline: today,
            repeat: Repeat.workdays.copyWith(afterDone: true),
            reminders: const {0, 5, 1440},
          ),
        ],
      );
      await tapText(tester, 'Task');
      expect(find.byType(EditTaskScreen), findsOneWidget);
      for (final icon in [
        Icons.schedule_rounded,
        Icons.timelapse_rounded,
        Icons.notifications_outlined,
        Icons.repeat_rounded,
        Icons.hourglass_bottom_rounded,
      ]) {
        await tap(tester, find.byIcon(icon).last);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        Navigator.of(tester.element(find.byType(EditTaskScreen))).pop();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }
}
