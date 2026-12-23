import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';

import 'fakes/fake_task_repository.dart';

Task task(int id, String title, {int? list, int? section, bool done = false}) =>
    Task(
      id: id,
      title: title,
      done: done,
      listId: list,
      sectionId: section,
      createdAt: DateTime(2026, 12),
      sortOrder: id,
    );

void main() {
  late FakeTaskRepository repo;

  Future<void> start(
    WidgetTester tester, {
    Locale? locale,
    bool empty = false,
  }) async {
    repo = empty
        ? FakeTaskRepository()
        : FakeTaskRepository(
            [
              task(1, 'Loose end'),
              task(2, 'Pick a date', list: 2),
              task(3, 'Book the venue', list: 2, section: 1),
              task(4, 'Old idea', list: 2, done: true),
            ],
            const [
              TaskList(id: 1, name: 'Personal', sortOrder: 0),
              TaskList(
                id: 2,
                name: 'Party',
                sortOrder: 1,
                parentId: 1,
                color: ListColor.rose,
              ),
              TaskList(id: 3, name: 'Work', sortOrder: 2, favourite: true),
            ],
            const [Section(id: 1, listId: 2, name: 'Place', sortOrder: 0)],
          );
    await tester.pumpWidget(
      RodToDoApp(
        repository: repo,
        clock: () => DateTime(2026, 12, 23, 9),
        locale: locale ?? const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Centre it: at the very top it would sit under the floating bar.
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openList(WidgetTester tester, String name) async {
    await tap(tester, find.text('Lists').first);
    await tap(tester, find.text(name));
  }

  Future<void> menu(WidgetTester tester, String tooltip, String item) async {
    await tap(tester, find.byTooltip(tooltip));
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  testWidgets('Lists tab shows built-in views and the tree', (tester) async {
    await start(tester);
    await tap(tester, find.text('Lists'));
    for (final t in ['Inbox', 'All tasks', 'Personal', 'Party', 'Work']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.text('3 open · 3 lists'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Work')).dy,
      lessThan(tester.getTopLeft(find.text('Personal')).dy),
      reason: 'favourites first',
    );
    expect(
      tester.getTopLeft(find.text('Party')).dx,
      greaterThan(tester.getTopLeft(find.text('Personal')).dx),
      reason: 'sub-lists are indented',
    );
  });

  testWidgets('creates a list with colour, parent and favourite', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Lists'));
    await tap(tester, find.text('New list'));
    await tap(tester, find.widgetWithText(FilledButton, 'Create list'));
    expect(find.text('Give it a name'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Garden');
    await tap(tester, find.bySemanticsLabel('Mint'));
    expect(find.text('Colour · Mint'), findsOneWidget);
    await tap(tester, find.text('Inside'));
    await tester.tap(find.widgetWithText(ListTile, 'Work'));
    await tester.pumpAndSettle();
    await tap(tester, find.byType(Switch));
    await tap(tester, find.widgetWithText(FilledButton, 'Create list'));

    final l = repo.lists.last;
    expect(
      (l.name, l.color, l.parentId, l.favourite),
      ('Garden', ListColor.mint, 3, true),
    );
    expect(find.text('Garden'), findsOneWidget);
  });

  testWidgets('a list shows sections; folding hides their tasks', (
    tester,
  ) async {
    await start(tester);
    await openList(tester, 'Party');
    expect(find.text('In Personal · 2 open'), findsOneWidget);
    expect(find.text('Pick a date'), findsOneWidget);
    expect(find.text('Book the venue'), findsOneWidget);
    expect(find.text('COMPLETED · 1'), findsOneWidget);
    expect(find.text('Loose end'), findsNothing);

    await tap(tester, find.text('Place'));
    expect(find.text('Book the venue'), findsNothing);
    expect(repo.sections.single.folded, isTrue);
  });

  testWidgets('new tasks land in the open list or section', (tester) async {
    await start(tester);
    await openList(tester, 'Party');
    expect(find.text('Add to Party…'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Add task'));
    await tester.enterText(find.byType(TextField), 'Send invitations');
    await tap(tester, find.widgetWithText(FilledButton, 'Add task'));
    expect(repo.tasks.last.listId, 2);
    expect(repo.tasks.last.sectionId, isNull);
    expect(repo.tasks.last.dueDate, isNull);

    await menu(tester, 'Actions for “Place”', 'Add task');
    await tester.enterText(find.byType(TextField), 'Check parking');
    await tap(tester, find.widgetWithText(FilledButton, 'Add task'));
    expect(repo.tasks.last.sectionId, 1);
  });

  testWidgets('adds, renames and deletes a section', (tester) async {
    await start(tester);
    await openList(tester, 'Party');
    await menu(tester, 'List actions', 'Add section');
    await tester.enterText(find.byType(TextField), 'Food');
    await tap(tester, find.text('Save'));
    expect(repo.sections.last.name, 'Food');

    await menu(tester, 'Actions for “Food”', 'Rename section');
    await tester.enterText(find.byType(TextField), 'Drinks');
    await tap(tester, find.text('Save'));
    expect(find.text('Drinks'), findsOneWidget);

    await menu(tester, 'Actions for “Drinks”', 'Delete section');
    expect(repo.sections, hasLength(1), reason: 'empty: no question');

    await menu(tester, 'Actions for “Place”', 'Delete section');
    expect(find.text('This also deletes its tasks: 1 task.'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Delete section'));
    expect(repo.tasks.any((t) => t.id == 3), isFalse);
    await tap(tester, find.text('Undo'));
    expect(repo.tasks.any((t) => t.id == 3), isTrue);
  });

  testWidgets('archives a list and restores it', (tester) async {
    await start(tester);
    await openList(tester, 'Party');
    await menu(tester, 'List actions', 'Archive');
    expect(find.text('Party'), findsNothing);
    expect(find.text('“Party” archived'), findsOneWidget);

    await tap(tester, find.text('Archive'));
    expect(find.text('1 list, hidden everywhere else'), findsOneWidget);
    await tap(tester, find.text('Restore'));
    expect(find.text('The archive is empty'), findsOneWidget);
    expect(repo.lists.any((l) => l.archived), isFalse);
  });

  testWidgets('deleting a list asks first and can be undone', (tester) async {
    await start(tester);
    await openList(tester, 'Party');
    await menu(tester, 'List actions', 'Delete');
    expect(find.text('Delete “Party”?'), findsOneWidget);
    expect(find.textContaining('1 section, 3 tasks'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(repo.lists, hasLength(3));

    await menu(tester, 'List actions', 'Delete');
    await tap(tester, find.widgetWithText(FilledButton, 'Delete list'));
    expect(repo.lists, hasLength(2));
    expect(repo.tasks, hasLength(1));
    await tap(tester, find.text('Undo'));
    expect(repo.lists, hasLength(3));
    expect(repo.tasks, hasLength(4));
  });

  testWidgets('empty states', (tester) async {
    await start(tester, empty: true);
    await openList(tester, 'Inbox');
    expect(find.text('This list is empty'), findsOneWidget);
    expect(find.byTooltip('List actions'), findsNothing);
  });

  group('accessibility', () {
    for (final dark in [false, true]) {
      testWidgets('list screens meet the guidelines '
          '(${dark ? 'dark' : 'light'})', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final handle = tester.ensureSemantics();
        await start(tester);
        Future<void> check() async {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        await tap(tester, find.text('Lists'));
        await check();
        await tap(tester, find.text('New list'));
        await check();
        await tester.tapAt(const Offset(20, 20));
        await tester.pumpAndSettle();
        await tap(tester, find.text('Party'));
        await check();
        handle.dispose();
      });
    }

    for (final code in ['en', 'de', 'ru']) {
      testWidgets('nothing overflows at 200% text on a phone ($code)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await start(tester, locale: Locale(code));
        final tab = {'en': 'Lists', 'de': 'Listen', 'ru': 'Списки'}[code]!;
        await tap(tester, find.text(tab));
        expect(tester.takeException(), isNull);
        await tap(tester, find.byIcon(Icons.add_rounded).first);
        expect(tester.takeException(), isNull);
        Navigator.of(tester.element(find.byType(TextField))).pop();
        await tester.pumpAndSettle();
        await tap(tester, find.text('Party'));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
