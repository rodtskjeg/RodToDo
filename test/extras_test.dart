import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/app_config.dart';
import 'package:to_do_app/data/app_files.dart';
import 'package:to_do_app/data/home_widget_updater.dart';
import 'package:to_do_app/data/settings_store.dart';
import 'package:to_do_app/domain/extras.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/settings/settings_controller.dart';
import 'package:to_do_app/ui/theme/accents.dart';
import 'package:to_do_app/ui/theme/rod_colors.dart';

import 'fakes/fake_task_repository.dart';

class _FakeHomeWidget implements HomeWidgetUpdater {
  final sent = <String>[];

  @override
  Future<void> update({
    required String title,
    required String empty,
    required List<Task> tasks,
  }) async => sent.add(
    PhoneHomeWidget.encode(title: title, empty: empty, tasks: tasks),
  );
}

void main() {
  final today = DateTime(2026, 12, 23);
  late FakeTaskRepository repo;
  late SettingsController settings;

  Task task(int id, String title, {DateTime? due, int? time}) => Task(
    id: id,
    title: title,
    createdAt: today,
    sortOrder: id,
    listId: 1,
    dueDate: due ?? today,
    dueTime: time,
  );

  setUp(() {
    settings = SettingsController(MemorySettingsStore());
    repo = FakeTaskRepository(
      [task(1, 'Water plants'), task(2, 'Buy milk')],
      const [TaskList(id: 1, name: 'Home', sortOrder: 0)],
    );
  });

  Future<void> start(
    WidgetTester tester, {
    AppConfig config = const AppConfig(),
    HomeWidgetUpdater? homeWidget,
    AppFiles? files,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      RodToDoApp(
        repository: repo,
        settings: settings,
        config: config,
        homeWidget: homeWidget,
        files: files,
        clock: () => DateTime(2026, 12, 23, 9),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('progress shows today, the goal and history', (tester) async {
    await settings.setGoal(2);
    for (var i = 0; i < 3; i++) {
      repo.completions.add(
        Completion(
          id: 100 + i,
          taskId: 1,
          title: 'Done $i',
          at: DateTime(2026, 12, i == 2 ? 22 : 23, 8, i),
        ),
      );
    }
    await start(tester);
    await tester.tap(find.byTooltip('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('2 done today'), findsOneWidget);
    expect(find.text('1 day in a row'), findsOneWidget);
    expect(find.bySemanticsLabel('Wednesday: 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuesday: 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Done 2'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Clear'));
    expect(repo.completions, isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repo.completions, hasLength(3));
  });

  testWidgets('a comment is added and deleted with undo', (tester) async {
    await start(tester);
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Attach file'), findsNothing, reason: 'no file storage');
    await tap(tester, find.text('Add comment'));
    await tester.enterText(find.byType(TextField).last, 'Two bottles');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(repo.comments.single.text, 'Two bottles');
    await tap(tester, find.byTooltip('Delete comment'));
    expect(repo.comments, isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Two bottles'), findsOneWidget);
  });

  testWidgets('a built-in template becomes a list', (tester) async {
    await start(tester);
    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Templates'));
    await tester.tap(find.text('Trip'));
    await tester.pumpAndSettle();
    expect(repo.lists.last.name, 'Trip');
    expect(repo.sections.map((s) => s.name), ['Before', 'Pack', 'Last day']);
    expect(find.text('Book the journey'), findsOneWidget);
  });

  testWidgets('swipes do what the settings say', (tester) async {
    await settings.setSwipes(
      right: SwipeAction.none,
      left: SwipeAction.priority,
    );
    await start(tester);
    await tester.drag(find.text('Buy milk'), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(repo.completions, isEmpty);
    await tester.drag(find.text('Buy milk'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Priority'), findsWidgets);
    Navigator.of(tester.element(find.text('Priority').last)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    await settings.setSwipes(right: SwipeAction.delete);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Buy milk'), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('a chosen colour is used at once', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Colour'));
    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();
    expect(settings.accent, 'teal');
    expect(tester.element(find.text('Colour')).rod.accent, accents['teal']!.$1);
  });

  test('every colour is readable in its theme', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final MapEntry(key: name, value: (light, dark)) in accents.entries) {
      for (final (theme, accent) in [
        (RodColors.light, light),
        (RodColors.dark, dark),
      ]) {
        final c = theme.withAccent(accent);
        expect(contrast(accent, c.bgBase), greaterThan(4.5), reason: name);
        expect(contrast(accent, c.onAccent), greaterThan(4.5), reason: name);
      }
    }
  });

  testWidgets('the home-screen widget follows the tasks', (tester) async {
    repo = FakeTaskRepository([
      task(1, 'Water plants'),
      task(2, 'Buy milk'),
      task(3, 'Late', due: DateTime(2026, 12, 20)),
      task(4, 'Friday', due: DateTime(2026, 12, 25), time: 540),
      task(5, 'Far away', due: DateTime(2027, 3)),
    ]);
    final widget = _FakeHomeWidget();
    await start(tester, homeWidget: widget);
    Map<String, dynamic> last() =>
        jsonDecode(widget.sent.last) as Map<String, dynamic>;
    List<dynamic> titles() => [
      for (final t in last()['tasks'] as List) (t as Map)['title'],
    ];
    expect(titles(), ['Late', 'Water plants', 'Buy milk', 'Friday']);
    expect((last()['tasks'] as List).last, {
      'title': 'Friday',
      'day': '2026-12-25',
      'time': 540,
    });
    await tester.tap(find.bySemanticsLabel('Mark “Buy milk” as done'));
    await tester.pumpAndSettle();
    expect(titles(), isNot(contains('Buy milk')));
  });

  testWidgets('a backup is made at the start', (tester) async {
    final dir = Directory.systemTemp.createTempSync('rodtodo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final files = AppFiles(() async => dir);
    await tester.runAsync(() async {
      await start(tester, files: files);
      for (var i = 0; i < 50 && (await files.backups()).isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final backup = (await files.backups()).single;
      expect(await backup.readAsString(), contains('Water plants'));
    });
  });

  testWidgets('switched-off extras have no entry points', (tester) async {
    await start(
      tester,
      config: const AppConfig(
        comments: false,
        templates: false,
        progress: false,
      ),
    );
    expect(find.byTooltip('Progress'), findsNothing);
    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
    expect(find.text('Templates'), findsNothing);
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Add comment'), findsNothing);
  });

  for (final locale in ['en', 'de', 'ru']) {
    testWidgets('extras fit at 200% text ($locale)', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      repo.completions.add(
        Completion(id: 9, taskId: 1, title: 'Water plants', at: today),
      );
      await start(tester, locale: Locale(locale));
      await tester.tap(find.byIcon(Icons.insights_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
