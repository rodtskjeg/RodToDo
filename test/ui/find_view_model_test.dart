import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/domain/task_query.dart';
import 'package:to_do_app/ui/tasks/task_list_view_model.dart';

import '../fakes/fake_task_repository.dart';

void main() {
  final today = DateTime(2026, 12, 23);
  Task task(int id, {int? parent, int? list, bool repeats = false}) => Task(
    id: id,
    title: 'Task $id',
    createdAt: today,
    sortOrder: id,
    parentId: parent,
    listId: list,
    dueDate: repeats ? today : null,
    repeat: repeats ? const Repeat(unit: RepeatUnit.day) : null,
  );
  late FakeTaskRepository repo;
  late TaskListViewModel vm;

  setUp(() async {
    repo = FakeTaskRepository(
      [
        task(1, list: 1),
        task(2, list: 1, parent: 1),
        task(3, repeats: true),
        task(4, list: 2),
      ],
      const [
        TaskList(id: 1, name: 'Work', sortOrder: 0),
        TaskList(id: 2, name: 'Old', sortOrder: 1, archived: true),
      ],
    );
    vm = TaskListViewModel(repo, clock: () => DateTime(2026, 12, 23, 9));
    await vm.load();
  });

  List<Task> pick(List<int> ids) => [for (final id in ids) vm.taskById(id)!];

  test('search skips the archive', () {
    expect(vm.search(const TaskQuery(text: 'task')).map((t) => t.id), [
      1,
      2,
      3,
    ]);
  });

  test('filters are saved, changed, deleted and restored', () async {
    final f = (await vm.createFilter(' Calls ', const TaskQuery(text: 'x')))!;
    expect(repo.filters.single.name, 'Calls');
    await vm.saveFilter(f.copyWith(name: 'Phone'));
    expect(vm.filters.single.name, 'Phone');
    final undo = await vm.deleteFilter(vm.filters.single);
    expect(repo.filters, isEmpty);
    await vm.undo(undo!);
    expect(repo.filters.single.query.text, 'x');
    expect(await vm.createFilter(' ', const TaskQuery()), isNull);
  });

  test('completing several: sub-tasks too, repeating ones move on', () async {
    final undo = await vm.completeAll(pick([1, 3]));
    expect(vm.taskById(1)!.done && vm.taskById(2)!.done, isTrue);
    expect(vm.taskById(3)!.done, isFalse);
    expect(vm.taskById(3)!.dueDate, DateTime(2026, 12, 24));
    await vm.undo(undo!);
    expect(vm.tasks.any((t) => t.done), isFalse);
  });

  test('moving several keeps a sub-task with its parent', () async {
    await vm.moveAll(pick([1, 2, 3]), null);
    expect(vm.taskById(1)!.listId, isNull);
    expect(vm.taskById(2)!.parentId, 1);
    expect(vm.taskById(2)!.listId, isNull);
  });

  test(
    'deleting several can be undone; a failed save changes nothing',
    () async {
      final undo = await vm.deleteAll(pick([1, 3]));
      expect(repo.tasks.map((t) => t.id), [4]);
      await vm.undo(undo!);
      expect(repo.tasks, hasLength(4));
      repo.failNext = true;
      expect(await vm.deleteAll(pick([1])), isNull);
      expect(vm.taskById(1), isNotNull);
    },
  );

  test('the calendar gets tasks by day', () {
    expect(vm.tasksByDay.keys, [today]);
  });
}
