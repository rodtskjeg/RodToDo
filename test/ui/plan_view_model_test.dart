import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/tasks/task_list_view_model.dart';

import '../fakes/fake_task_repository.dart';

void main() {
  final today = DateTime(2026, 12, 23);
  Task task(
    int id, {
    int? due,
    int? time,
    int? deadline,
    int? parent,
    int? list,
    bool done = false,
    Repeat? repeat,
    Set<int> reminders = const {},
  }) => Task(
    id: id,
    title: '$id',
    createdAt: DateTime(2026, 12),
    sortOrder: id,
    done: done,
    parentId: parent,
    listId: list,
    dueDate: due == null ? null : DateTime(2026, 12, 23 + due),
    dueTime: time,
    deadline: deadline == null ? null : DateTime(2026, 12, 23 + deadline),
    repeat: repeat,
    reminders: reminders,
  );

  late FakeTaskRepository repo;
  Future<TaskListViewModel> start(
    List<Task> tasks, [
    List<TaskList> lists = const [],
  ]) async {
    repo = FakeTaskRepository(tasks, lists);
    final vm = TaskListViewModel(repo, clock: () => DateTime(2026, 12, 23, 9));
    await vm.load();
    return vm;
  }

  Iterable<int> ids(Iterable<Task> tasks) => tasks.map((t) => t.id);

  test(
    'completing a repeating task moves it on; undo brings it back',
    () async {
      final vm = await start([
        task(
          1,
          due: -2,
          deadline: 0,
          repeat: const Repeat(unit: RepeatUnit.day),
        ),
        task(2, parent: 1, done: true),
        task(3, parent: 1),
      ]);
      final undo = await vm.toggle(vm.taskById(1)!);
      final t = vm.taskById(1)!;
      expect(t.done, isFalse);
      expect(t.dueDate, DateTime(2026, 12, 24));
      expect(t.deadline, DateTime(2026, 12, 26), reason: 'same distance');
      expect(vm.taskById(2)!.done, isFalse, reason: 'starts over');
      await vm.undo(undo!);
      expect(vm.taskById(1)!.dueDate, DateTime(2026, 12, 21));
      expect(vm.taskById(2)!.done, isTrue);
    },
  );

  test('timed tasks come first within a day', () async {
    final vm = await start([
      task(1, due: 0),
      task(2, due: 0, time: 900),
      task(3, due: 0, time: 540),
      task(4, due: -1),
      task(5, due: 1),
      task(6, due: 1, time: 60),
    ]);
    expect(ids(vm.todayOpen), [4, 3, 2, 1]);
    expect(ids(vm.upcoming.single.tasks), [6, 5]);
  });

  test('a deadline alone also puts a task on its day', () async {
    final vm = await start([
      task(1, deadline: 0),
      task(2, due: 5, deadline: 2),
      task(3),
    ]);
    expect(ids(vm.todayOpen), [1]);
    expect(vm.upcoming.single.day, DateTime(2026, 12, 25));
  });

  test('removing the date also removes time, repeat and reminders', () async {
    final vm = await start([
      task(1, due: 0, time: 600, repeat: Repeat.workdays, reminders: {10}),
    ]);
    expect(vm.reminders, hasLength(1));
    await vm.save(vm.taskById(1)!.copyWith(dueDate: () => null));
    final t = repo.tasks.single;
    expect((t.dueTime, t.repeat, t.reminders.length), (null, null, 0));
    expect(vm.reminders, isEmpty);
  });

  test('adding keeps every planned detail', () async {
    final vm = await start([]);
    await vm.add(
      TaskDraft(
        title: ' Call ',
        dueDate: today,
        dueTime: 600,
        duration: 30,
        deadline: DateTime(2026, 12, 31),
        repeat: Repeat.workdays,
        reminders: const {10},
      ),
    );
    final t = repo.tasks.single;
    expect((t.title, t.dueTime, t.duration), ('Call', 600, 30));
    expect((t.repeat, t.deadline), (Repeat.workdays, DateTime(2026, 12, 31)));
    expect(t.reminders, {10});
  });

  test('archived lists stay silent', () async {
    final vm = await start(
      [
        task(1, due: 0, time: 600, reminders: {0}, list: 1),
      ],
      const [TaskList(id: 1, name: 'Old', sortOrder: 0, archived: true)],
    );
    expect(vm.reminders, isEmpty);
    expect(today, vm.today);
  });
}
