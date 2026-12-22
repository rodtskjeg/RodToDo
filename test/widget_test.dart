import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:to_do_app/main.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('rodtodo_test');
    Hive.init(dir.path);
    await Hive.openBox('toDoBox');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  // Hive writes real files, so saving must run outside the fake test clock.
  Future<void> save(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
  }

  Future<void> openAddDialog(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the app name, not the template title', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('RodToDo'), findsOneWidget);
    expect(find.text('Counter App'), findsNothing);
  });

  testWidgets('adds a task and keeps it in storage', (tester) async {
    await tester.pumpWidget(const MyApp());
    await openAddDialog(tester);
    await tester.enterText(find.byType(TextField), 'Buy milk');
    await save(tester);

    expect(find.text('Buy milk'), findsOneWidget);
    final stored = Hive.box('toDoBox').get('TODOLIST') as List;
    expect(stored.any((t) => t[0] == 'Buy milk'), isTrue);
  });

  testWidgets('rejects an empty task', (tester) async {
    await tester.pumpWidget(const MyApp());
    final before = tester.widgetList(find.byType(Checkbox)).length;
    await openAddDialog(tester);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.widgetList(find.byType(Checkbox)).length, before);
  });

  testWidgets('cancel clears the typed text', (tester) async {
    await tester.pumpWidget(const MyApp());
    await openAddDialog(tester);
    await tester.enterText(find.byType(TextField), 'draft');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await openAddDialog(tester);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('long titles wrap instead of overflowing', (tester) async {
    await tester.pumpWidget(const MyApp());
    await openAddDialog(tester);
    await tester.enterText(
      find.byType(TextField),
      'A very long task title that will certainly not fit on one line of a phone',
    );
    await save(tester);

    expect(tester.takeException(), isNull);
  });
}
