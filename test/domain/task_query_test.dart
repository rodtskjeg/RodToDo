import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/domain/task_query.dart';
import 'package:to_do_app/domain/view_options.dart';

void main() {
  final today = DateTime(2026, 12, 23);
  Task task(
    int id, {
    String title = 'Task',
    String? note,
    int? due,
    int? time,
    int? list,
    bool done = false,
    Priority priority = Priority.none,
    Set<int> labels = const {},
  }) => Task(
    id: id,
    title: title,
    note: note,
    done: done,
    createdAt: DateTime(2026, 12, id),
    sortOrder: id,
    dueDate: due == null ? null : DateTime(2026, 12, 23 + due),
    dueTime: time,
    listId: list,
    priority: priority,
    labelIds: labels,
  );
  bool hit(TaskQuery q, Task t) => q.matches(t, today);

  test('text: every word, in title or note, any case', () {
    final t = task(1, title: 'Call Anna', note: 'About the VENUE');
    expect(hit(const TaskQuery(text: ' anna venue '), t), isTrue);
    expect(hit(const TaskQuery(text: 'anna bob'), t), isFalse);
    expect(
      hit(const TaskQuery(text: 'ПОЗВ'), task(2, title: 'Позвонить')),
      isTrue,
    );
  });

  test('due ranges', () {
    List<int> found(DueFilter f) => [
      for (final d in [-1, 0, 6, 7])
        if (hit(TaskQuery(due: f), task(1, due: d))) d,
    ];
    expect(found(DueFilter.overdue), [-1]);
    expect(found(DueFilter.today), [0]);
    expect(found(DueFilter.week), [0, 6]);
    expect(hit(const TaskQuery(due: DueFilter.none), task(1)), isTrue);
  });

  test('parts combine with and, choices with or', () {
    const q = TaskQuery(
      priorities: {Priority.high, Priority.low},
      labelIds: {1, 2},
      listIds: {TaskQuery.inbox},
    );
    expect(hit(q, task(1, priority: Priority.low, labels: {2})), isTrue);
    expect(hit(q, task(1, priority: Priority.low)), isFalse);
    expect(
      hit(q, task(1, priority: Priority.low, labels: {2}, list: 4)),
      isFalse,
    );
    expect(hit(const TaskQuery(done: true), task(1)), isFalse);
    expect(hit(const TaskQuery(done: true), task(1, done: true)), isTrue);
  });

  test('stored queries round-trip; broken ones are empty', () {
    const q = TaskQuery(
      text: 'a "b"',
      due: DueFilter.week,
      priorities: {Priority.high, Priority.low},
      labelIds: {3, 1},
      listIds: {0},
      done: true,
    );
    expect(TaskQuery.decode(q.encode()), q);
    expect(TaskQuery.decode('nonsense').isEmpty, isTrue);
    expect(
      TaskQuery.decode('{"due":"x","priorities":[1],"labelIds":"y"}').isEmpty,
      isTrue,
    );
  });

  List<List<int>> ids(List<Task> tasks, ViewOptions o) => [
    for (final g in arrange(
      tasks,
      o,
      today: today,
      labelText: (t) => t.labelIds.contains(1) ? 'phone' : '',
    ))
      [for (final t in g.tasks) t.id],
  ];

  test('sorting keeps the manual order for equal tasks', () {
    final tasks = [
      task(1),
      task(2, title: 'b', due: 1, priority: Priority.low),
      task(3, title: 'A', due: 1, time: 60, priority: Priority.high),
      task(4),
    ];
    List<int> by(TaskSort s) => ids(tasks, ViewOptions(sort: s)).single;
    expect(by(TaskSort.manual), [1, 2, 3, 4]);
    expect(by(TaskSort.date), [3, 2, 1, 4]);
    expect(by(TaskSort.priority), [3, 2, 1, 4]);
    expect(by(TaskSort.name), [3, 2, 1, 4]);
    expect(by(TaskSort.created), [4, 3, 2, 1]);
  });

  test('grouping: overdue first, "none" last', () {
    final tasks = [
      task(1),
      task(2, due: 1, labels: {1}),
      task(3, due: -1, priority: Priority.high),
      task(4, due: -5),
      task(5, due: 0),
    ];
    expect(ids(tasks, const ViewOptions(group: TaskGrouping.date)), [
      [3, 4],
      [5],
      [2],
      [1],
    ]);
    expect(ids(tasks, const ViewOptions(group: TaskGrouping.priority)), [
      [3],
      [1, 2, 4, 5],
    ]);
    expect(ids(tasks, const ViewOptions(group: TaskGrouping.label)), [
      [2],
      [1, 3, 4, 5],
    ]);
  });

  test('view options round-trip', () {
    const o = ViewOptions(
      sort: TaskSort.name,
      group: TaskGrouping.label,
      board: true,
    );
    expect(ViewOptions.decode(o.encode()), o);
    expect(ViewOptions.decode('x,y'), const ViewOptions());
  });
}
