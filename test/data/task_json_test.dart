import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/task_json.dart';
import 'package:to_do_app/domain/task.dart';

void main() {
  final tasks = [
    Task(
      id: 1,
      title: 'Call the dentist',
      createdAt: DateTime.utc(2026, 12, 1, 8),
      sortOrder: 0,
      dueDate: DateTime(2026, 12, 21),
      note: 'Bring the insurance card',
      highPriority: true,
    ),
    Task(
      id: 2,
      title: 'Позвонить маме',
      done: true,
      createdAt: DateTime.utc(2026, 12, 2),
      sortOrder: 1,
    ),
  ];

  test('round-trips every field, including Cyrillic', () {
    final json = TaskJson.encode(tasks, exportedAt: DateTime.utc(2026, 12, 22));
    final back = TaskJson.decode(json);
    expect(back, tasks);
  });

  test('due dates stay calendar days', () {
    final json = TaskJson.encode(tasks, exportedAt: DateTime.utc(2026));
    expect(json, contains('"dueDate": "2026-12-21"'));
  });

  test('rejects files that are not RodToDo exports', () {
    expect(() => TaskJson.decode('{"hello": 1}'), throwsFormatException);
    expect(() => TaskJson.decode('not json'), throwsFormatException);
    expect(
      () => TaskJson.decode('{"app":"RodToDo","version":1,"tasks":[{"id":1}]}'),
      throwsFormatException,
    );
  });

  test('rejects a newer format version', () {
    expect(
      () => TaskJson.decode('{"app":"RodToDo","version":99,"tasks":[]}'),
      throwsFormatException,
    );
  });
}
