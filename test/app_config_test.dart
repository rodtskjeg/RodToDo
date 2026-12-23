import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/app.dart';
import 'package:to_do_app/app_config.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/theme/rod_colors.dart';

import 'fakes/fake_task_repository.dart';

void main() {
  Future<void> start(WidgetTester tester, AppConfig config) async {
    await tester.pumpWidget(
      RodToDoApp(
        repository: FakeTaskRepository(
          [
            Task(
              id: 1,
              title: 'Call',
              createdAt: DateTime(2026, 12),
              sortOrder: 0,
              dueDate: DateTime(2026, 12, 23),
            ),
          ],
          const [TaskList(id: 1, name: 'Work', sortOrder: 0)],
        ),
        config: config,
        clock: () => DateTime(2026, 12, 23, 9),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('switched-off features have no entry points', (tester) async {
    await start(
      tester,
      const AppConfig(labels: false, sections: false, subtasks: false),
    );
    await tester.longPress(find.text('Call'));
    await tester.pumpAndSettle();
    expect(find.text('Duplicate'), findsOneWidget);
    expect(find.text('Add sub-task'), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Labels'), findsNothing);
    expect(find.text('Add sub-task'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('Labels'), findsNothing);
    Navigator.of(tester.element(find.byType(TextField))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    expect(find.text('Labels'), findsNothing);
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.text('Add section'), findsNothing);
    await tester.tap(find.byTooltip('List actions'));
    await tester.pumpAndSettle();
    expect(find.text('Edit list'), findsOneWidget);
    expect(find.text('Add section'), findsNothing);
  });

  testWidgets('name and accent come from the config', (tester) async {
    await start(
      tester,
      const AppConfig(name: 'Tidy', lightAccent: Color(0xFFFFD54F)),
    );
    final c = tester.element(find.text('Call')).rod;
    expect(c.accent, const Color(0xFFFFD54F));
    expect(c.onAccent, RodColors.dark.onAccent, reason: 'dark text on yellow');
    expect(tester.widget<Title>(find.byType(Title).first).title, 'Tidy');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Tidy keeps your tasks'),
      200,
    );
    expect(find.textContaining('Tidy keeps your tasks'), findsOneWidget);
  });

  test('default accents keep the designed text colours', () {
    const config = AppConfig();
    final light = RodColors.light.withAccent(config.lightAccent);
    final dark = RodColors.dark.withAccent(config.darkAccent);
    expect(light.accent, RodColors.light.accent);
    expect(light.onAccent, RodColors.light.onAccent);
    expect(dark.accent, RodColors.dark.accent);
    expect(dark.onAccent, RodColors.dark.onAccent);
  });
}
