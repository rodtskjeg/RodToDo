import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';

import 'fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;
  final today = DateTime(2026, 12, 23);

  Future<void> start(WidgetTester tester, {Locale? locale}) async {
    Task task(
      int id,
      String title, {
      int? list,
      int? parent,
      bool done = false,
      Set<int> labels = const {},
    }) => Task(
      id: id,
      title: title,
      done: done,
      listId: list,
      parentId: parent,
      labelIds: labels,
      dueDate: parent == null ? today : null,
      createdAt: DateTime(2026, 12),
      sortOrder: id,
    );
    repo = FakeTaskRepository(
      [
        task(1, 'Plan the party', list: 1, labels: {1}),
        task(2, 'Ask for offers', list: 1, parent: 1, done: true),
        task(3, 'Visit two places', list: 1, parent: 1),
      ],
      const [
        TaskList(id: 1, name: 'Party', sortOrder: 0),
        TaskList(id: 2, name: 'Work', sortOrder: 1),
      ],
      const [Section(id: 1, listId: 1, name: 'Place', sortOrder: 0)],
      const [Label(id: 1, name: 'phone')],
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
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  Task stored(int id) => repo.tasks.firstWhere((t) => t.id == id);

  testWidgets('a row shows sub-task progress and labels', (tester) async {
    await start(tester);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('phone'), findsOneWidget);
  });

  testWidgets('quick add sets list, priority and a new label', (tester) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Call the band');
    await tapText(tester, 'Inbox');
    await tapText(tester, 'Party');
    await tapText(tester, 'Priority');
    await tapText(tester, 'Medium');
    await tapText(tester, 'Labels');
    await tester.enterText(find.byType(TextField).last, 'music');
    await tester.pumpAndSettle();
    await tapText(tester, 'Create “music”');
    await tapText(tester, 'Done');
    await tap(tester, find.widgetWithText(FilledButton, 'Add task'));

    final added = repo.tasks.last;
    expect(added.title, 'Call the band');
    expect((added.listId, added.priority), (1, Priority.medium));
    expect(repo.labels.last.name, 'music');
    expect(added.labelIds, {repo.labels.last.id});
  });

  testWidgets('edit screen changes list, section, priority and labels', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, 'Plan the party');
    await tapText(tester, 'Section');
    await tapText(tester, 'Place');
    expect(stored(1).sectionId, 1);
    expect(stored(3).sectionId, 1, reason: 'sub-tasks move along');

    await tapText(tester, 'Priority');
    await tapText(tester, 'Low');
    expect(stored(1).priority, Priority.low);

    await tapText(tester, 'Labels');
    await tapText(tester, 'phone');
    await tapText(tester, 'Done');
    expect(stored(1).labelIds, isEmpty);

    await tapText(tester, 'List');
    await tapText(tester, 'Work');
    expect((stored(1).listId, stored(1).sectionId), (2, null));
    expect(find.text('Section'), findsNothing, reason: 'Work has none');
  });

  testWidgets('sub-tasks: add, complete, open; completing the parent can be '
      'undone', (tester) async {
    await start(tester);
    await tapText(tester, 'Plan the party');
    expect(find.text('SUB-TASKS · 1 OF 2'), findsOneWidget);

    await tapText(tester, 'Add sub-task');
    await tester.enterText(find.byType(TextField).last, 'Pay deposit');
    await tapText(tester, 'Save');
    expect(repo.tasks.last.parentId, 1);
    expect(find.text('SUB-TASKS · 1 OF 3'), findsOneWidget);

    await tapText(tester, 'Mark as done');
    expect(repo.tasks.every((t) => t.done), isTrue);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(stored(1).done, isFalse);
    expect(stored(2).done, isTrue);
    expect(stored(3).done, isFalse);

    await tapText(tester, 'Visit two places');
    expect(find.text('Section'), findsNothing, reason: 'follows its parent');
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Visit two places',
    );
  });

  testWidgets('leaving right after typing keeps the text', (tester) async {
    await start(tester);
    await tapText(tester, 'Plan the party');
    await tester.enterText(find.byType(TextField).first, 'Plan it');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(stored(1).title, 'Plan it');
  });

  testWidgets('menu moves and duplicates a task', (tester) async {
    await start(tester);
    await tester.longPress(find.text('Plan the party'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.text('Moved to Work'), findsOneWidget);
    expect(stored(1).listId, 2);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(stored(1).listId, 1);

    await tester.longPress(find.text('Plan the party'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(find.text('Plan the party'), findsNWidgets(2));
    expect(repo.tasks, hasLength(5), reason: 'task and its open sub-task');
  });

  testWidgets('labels: open, rename, refuse a taken name, delete', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, 'Lists');
    await tapText(tester, 'Labels');
    await tester.tap(find.byTooltip('New label'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'PHONE');
    await tapText(tester, 'Save');
    expect(find.text('This label already exists'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'quick');
    await tapText(tester, 'Save');
    expect(repo.labels, hasLength(2));

    await tapText(tester, 'phone');
    expect(find.text('Plan the party'), findsOneWidget);
    await tester.tap(find.byTooltip('Label actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename label'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'calls');
    await tapText(tester, 'Save');
    expect(repo.labels.first.name, 'calls');

    await tester.tap(find.byTooltip('Label actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete label'));
    await tester.pumpAndSettle();
    expect(stored(1).labelIds, isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(stored(1).labelIds, {1});
  });

  group('accessibility', () {
    for (final dark in [false, true]) {
      testWidgets('edit, pickers and labels meet the guidelines '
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

        await check();
        await tapText(tester, 'Plan the party');
        await check();
        await tapText(tester, 'Labels');
        await check();
        await tapText(tester, 'Done');
        await tapText(tester, 'List');
        await check();
        handle.dispose();
      });
    }

    for (final (code, labels) in [
      ('en', 'Labels'),
      ('de', 'Labels'),
      ('ru', 'Метки'),
    ]) {
      testWidgets('nothing overflows at 200% text on a phone ($code)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await start(tester, locale: Locale(code));
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Navigator.of(tester.element(find.byType(TextField))).pop();
        await tester.pumpAndSettle();
        await tapText(tester, 'Plan the party');
        expect(tester.takeException(), isNull);
        await tapText(tester, labels);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
