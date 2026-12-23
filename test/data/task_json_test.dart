import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/task_json.dart';
import 'package:to_do_app/domain/organise.dart';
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
      priority: Priority.high,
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
    final json = TaskJson.encode(
      Snapshot(tasks: tasks),
      exportedAt: DateTime.utc(2026, 12, 22),
    );
    final back = TaskJson.decode(json);
    expect(back.tasks, tasks);
  });

  test('due dates stay calendar days', () {
    final json = TaskJson.encode(
      Snapshot(tasks: tasks),
      exportedAt: DateTime.utc(2026),
    );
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

  test('format 2 round-trips lists, sections, labels and links', () {
    final data = Snapshot(
      lists: const [
        TaskList(id: 1, name: 'Home', sortOrder: 0, favourite: true),
        TaskList(
          id: 2,
          name: 'Attic',
          sortOrder: 1,
          color: ListColor.rose,
          parentId: 1,
          archived: true,
        ),
      ],
      sections: const [
        Section(id: 5, listId: 2, name: 'Boxes', sortOrder: 0, folded: true),
      ],
      labels: const [Label(id: 3, name: 'heavy')],
      tasks: [
        Task(
          id: 1,
          title: 'Carry',
          createdAt: DateTime.utc(2026),
          sortOrder: 0,
          priority: Priority.low,
          listId: 2,
          sectionId: 5,
          labelIds: const {3},
        ),
        Task(
          id: 2,
          title: 'Gloves',
          createdAt: DateTime.utc(2026),
          sortOrder: 1,
          listId: 2,
          parentId: 1,
        ),
      ],
    );
    final back = TaskJson.decode(
      TaskJson.encode(data, exportedAt: DateTime.utc(2026)),
    );
    expect(back.lists, data.lists);
    expect(back.sections, data.sections);
    expect(back.labels, data.labels);
    expect(back.tasks, data.tasks);
  });

  test('format 1 files still import', () {
    final data = TaskJson.decode(
      '{"app":"RodToDo","version":1,"tasks":[{"id":1,"title":"Old",'
      '"done":false,"createdAt":"2026-12-01T08:00:00.000Z","sortOrder":0,'
      '"dueDate":null,"note":null,"highPriority":true}]}',
    );
    expect(data.lists, isEmpty);
    expect(data.tasks.single.priority, Priority.high);
    expect(data.tasks.single.listId, isNull);
  });

  test('repairs links that point to nothing or in circles', () {
    const at = '"createdAt":"2026-12-01T08:00:00.000Z"';
    final data = TaskJson.decode(
      '{"app":"RodToDo","version":2,'
      '"lists":[{"id":1,"name":"A","color":"blue","parentId":2,"sortOrder":0},'
      '{"id":2,"name":"B","color":"unknown","parentId":1,"sortOrder":1}],'
      '"sections":[{"id":7,"listId":44,"name":"Lost","sortOrder":0}],'
      '"labels":[{"id":3,"name":"x"}],'
      '"tasks":[{"id":1,"title":"t",$at,"sortOrder":0,"listId":99,'
      '"sectionId":7,"parentId":50,"labelIds":[3,8]},'
      '{"id":2,"title":"loop",$at,"sortOrder":1,"parentId":2}]}',
    );
    final byId = {for (final l in data.lists) l.id: l};
    expect(
      byId[1]!.parentId == null || byId[2]!.parentId == null,
      isTrue,
      reason: 'the circle is cut',
    );
    expect(byId[2]!.color, ListColor.blue);
    expect(data.sections, isEmpty);
    final t = data.tasks.first;
    expect(t.listId, isNull);
    expect(t.sectionId, isNull);
    expect(t.parentId, isNull);
    expect(t.labelIds, {3});
    expect(data.tasks[1].parentId, isNull);
  });
}
