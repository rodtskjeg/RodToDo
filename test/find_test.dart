import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/find/calendar_screen.dart';
import 'package:to_do_app/ui/lists/board_view.dart';
import 'package:to_do_app/ui/widgets/task_row.dart';

import 'fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;
  final today = DateTime(2026, 12, 23);

  Future<void> start(WidgetTester tester, {String locale = 'en'}) async {
    Task task(
      int id,
      String title, {
      int? due,
      int? list,
      int? section,
      Priority priority = Priority.none,
    }) => Task(
      id: id,
      title: title,
      createdAt: today,
      sortOrder: id,
      dueDate: due == null ? null : DateTime(2026, 12, 23 + due),
      listId: list,
      sectionId: section,
      priority: priority,
    );
    repo = FakeTaskRepository(
      [
        task(1, 'Zebra', due: 0),
        task(2, 'Apple', due: 0, priority: Priority.high),
        task(3, 'Book venue', due: 2, list: 1, section: 1),
        task(4, 'Order cake', list: 1, section: 2),
      ],
      const [TaskList(id: 1, name: 'Party', sortOrder: 0)],
      const [
        Section(id: 1, listId: 1, name: 'Place', sortOrder: 0),
        Section(id: 2, listId: 1, name: 'Food', sortOrder: 1),
      ],
      const [Label(id: 1, name: 'phone')],
    );
    await tester.pumpWidget(
      RodToDoApp(
        repository: repo,
        clock: () => DateTime(2026, 12, 23, 9),
        locale: Locale(locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);
  Future<void> tapTip(WidgetTester tester, String tip) =>
      tap(tester, find.byTooltip(tip).last);
  Task stored(int id) => repo.tasks.firstWhere((t) => t.id == id);
  Finder row(String title) => find.widgetWithText(TaskRow, title);
  double top(WidgetTester tester, String title) =>
      tester.getTopLeft(row(title)).dy;

  Future<void> openParty(WidgetTester tester) async {
    await tapText(tester, 'Lists');
    await tapText(tester, 'Party');
  }

  testWidgets('search, narrow down, save, change and delete a filter', (
    tester,
  ) async {
    await start(tester);
    await tapTip(tester, 'Search');
    expect(find.text('Find any task'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    await tapTip(tester, 'Clear text');
    await tapText(tester, 'Priority');
    await tapText(tester, 'High');
    await tapText(tester, 'Done');
    expect(row('Apple'), findsOneWidget);
    expect(row('Zebra'), findsNothing);
    await tapText(tester, 'Save as filter');
    await tester.enterText(find.byType(TextField).last, 'Urgent');
    await tapText(tester, 'Save');
    expect(repo.filters.single.query.priorities, {Priority.high});
    expect(find.text('Save changes'), findsNothing);

    await tapText(tester, 'Lists');
    await tapText(tester, 'Party');
    await tapText(tester, 'Done');
    expect(find.text('Nothing found'), findsOneWidget);
    await tapText(tester, 'Save changes');
    expect(repo.filters.single.query.listIds, {1});

    await tapTip(tester, 'Filter actions');
    await tapText(tester, 'Delete filter');
    expect(repo.filters, isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Lists');
    expect(find.text('Urgent'), findsOneWidget);
  });

  testWidgets('sorting and grouping all tasks', (tester) async {
    await start(tester);
    await tapText(tester, 'Lists');
    await tapText(tester, 'All tasks');
    expect(top(tester, 'Zebra'), lessThan(top(tester, 'Apple')));
    await tapTip(tester, 'View');
    await tapText(tester, 'Name');
    await tapText(tester, 'Done');
    expect(top(tester, 'Apple'), lessThan(top(tester, 'Zebra')));
    await tapTip(tester, 'View');
    await tapText(tester, 'Date');
    await tapText(tester, 'Done');
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('NO DATE'), findsOneWidget);
  });

  testWidgets('board: drag to another column, menu on release', (tester) async {
    await start(tester);
    await openParty(tester);
    await tapTip(tester, 'View');
    await tapText(tester, 'Board');
    await tapText(tester, 'Done');
    expect(find.byType(BoardView), findsOneWidget);
    expect(find.text('Place · 1'), findsOneWidget);

    final from = tester.getCenter(row('Book venue'));
    final drag = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 700));
    await drag.moveBy(const Offset(40, 0));
    await tester.pump();
    await drag.moveTo(tester.getCenter(find.text('Food · 1')));
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();
    expect(stored(3).sectionId, 2);
    expect(find.text('Food · 2'), findsOneWidget);

    await tester.longPress(row('Order cake'));
    await tester.pumpAndSettle();
    expect(find.text('Move to list'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar: choose a day, turn the month, add there', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, 'Upcoming');
    await tapTip(tester, 'Calendar');
    expect(row('Zebra'), findsOneWidget);
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    expect(row('Book venue'), findsOneWidget);
    expect(row('Zebra'), findsNothing);
    await tapTip(tester, 'Next month');
    expect(find.text('January 2027'), findsOneWidget);
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'New year');
    await tap(tester, find.widgetWithText(FilledButton, 'Add task'));
    expect(repo.tasks.last.dueDate, DateTime(2027, 1, 5));
    expect(find.byType(CalendarScreen), findsOneWidget);
  });

  testWidgets('select several, change them, undo; back ends it', (
    tester,
  ) async {
    await start(tester);
    Future<void> selectBoth() async {
      await tester.longPress(row('Zebra'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Select');
      await tester.tap(row('Apple'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
    }

    await selectBoth();
    await tapTip(tester, 'Set priority');
    await tapText(tester, 'Medium');
    expect(stored(1).priority, Priority.medium);
    expect(stored(2).priority, Priority.medium);
    expect(find.textContaining('selected'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(stored(2).priority, Priority.high);

    await selectBoth();
    await tapTip(tester, 'Move to list');
    await tapText(tester, 'Party');
    expect((stored(1).listId, stored(2).listId), (1, 1));

    await selectBoth();
    await tapTip(tester, 'Add labels');
    await tapText(tester, 'phone');
    await tapText(tester, 'Done');
    expect(stored(1).labelIds, {1});

    await selectBoth();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('selected'), findsNothing);
    expect(row('Zebra'), findsOneWidget);

    await selectBoth();
    await tapTip(tester, 'Delete');
    expect(repo.tasks.map((t) => t.id), [3, 4]);
  });

  for (final brightness in Brightness.values) {
    testWidgets('[${brightness.name}] tap targets, names and contrast', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final handle = tester.ensureSemantics();
      await start(tester);
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await tester.longPress(row('Zebra'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Select');
      await check();
      await tapTip(tester, 'End selection');
      await tapText(tester, 'Upcoming');
      await tapTip(tester, 'Calendar');
      await check();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tapTip(tester, 'Search');
      await tester.enterText(find.byType(TextField), 'e');
      await tester.pumpAndSettle();
      await check();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await openParty(tester);
      await tapTip(tester, 'View');
      await check();
      await tapText(tester, 'Board');
      await tapText(tester, 'Done');
      await check();
      handle.dispose();
    });
  }

  for (final code in ['en', 'de', 'ru']) {
    testWidgets('[$code] nothing overflows at 200% text', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await start(tester, locale: code);
      Future<void> back() async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      await tap(tester, find.byIcon(Icons.search_rounded));
      await tester.enterText(find.byType(TextField), 'e');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await back();
      await Scrollable.ensureVisible(
        tester.element(row('Zebra')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.longPress(row('Zebra'));
      await tester.pumpAndSettle();
      await tap(tester, find.byIcon(Icons.checklist_rounded));
      expect(tester.takeException(), isNull);
      await back();
      final tabs = {
        'en': ('Upcoming', 'Lists'),
        'de': ('Demnächst', 'Listen'),
        'ru': ('Скоро', 'Списки'),
      }[code]!;
      await tapText(tester, tabs.$1);
      await tap(tester, find.byIcon(Icons.calendar_month_outlined));
      expect(tester.takeException(), isNull);
      await back();
      await tapText(tester, tabs.$2);
      await tapText(tester, 'Party');
      await tap(tester, find.byIcon(Icons.tune_rounded));
      expect(tester.takeException(), isNull);
      await tap(
        tester,
        find.text({'en': 'Board', 'de': 'Board', 'ru': 'Доска'}[code]!),
      );
      await back();
      expect(find.byType(BoardView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
