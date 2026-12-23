import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/tasks/task_list_view_model.dart';

import '../fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;
  late TaskListViewModel vm;

  Task task(int id, String title, {bool done = false}) => Task(
    id: id,
    title: title,
    done: done,
    createdAt: DateTime(2026, 12, 1),
    sortOrder: id,
  );

  setUp(() {
    repo = FakeTaskRepository([task(1, 'a'), task(2, 'b', done: true)]);
    vm = TaskListViewModel(repo);
  });

  test('load fills the list and clears loading', () async {
    expect(vm.isLoading, isTrue);
    await vm.load();
    expect(vm.isLoading, isFalse);
    expect(vm.tasks.map((t) => t.title), ['a', 'b']);
  });

  test('load failure is kept as loadError', () async {
    repo.failNext = true;
    await vm.load();
    expect(vm.loadError, isNotNull);
    expect(vm.tasks, isEmpty);
  });

  test('add trims, rejects empty and stores the task', () async {
    await vm.load();
    expect(await vm.add(const TaskDraft(title: '   ')), isFalse);
    expect(await vm.add(const TaskDraft(title: '  c  ')), isTrue);
    expect(vm.tasks.last.title, 'c');
    expect(repo.tasks.last.title, 'c');
  });

  test('toggle flips done and saves it', () async {
    await vm.load();
    await vm.toggle(vm.tasks.first);
    expect(vm.tasks.first.done, isTrue);
    expect(repo.tasks.first.done, isTrue);
  });

  test('a failed save reverts the change and reports an error', () async {
    await vm.load();
    repo.failNext = true;
    await vm.toggle(vm.tasks.first);
    expect(vm.tasks.first.done, isFalse);
    expect(vm.takeError(), TaskError.saveFailed);
    expect(vm.takeError(), isNull, reason: 'errors are reported once');
  });

  test('delete removes the task and undo brings it back', () async {
    await vm.load();
    final a = vm.tasks.first;
    final undo = await vm.delete(a);
    expect(vm.tasks.map((t) => t.title), ['b']);
    await vm.undo(undo!);
    expect(vm.tasks.map((t) => t.title), ['a', 'b']);
    expect(repo.tasks.length, 2);
  });

  group('views', () {
    final today = DateTime(2026, 12, 22);
    Task dated(int id, String title, int offset, {bool done = false}) => Task(
      id: id,
      title: title,
      done: done,
      createdAt: DateTime(2026, 12, 1),
      sortOrder: id,
      dueDate: today.add(Duration(days: offset)),
    );

    setUp(() async {
      repo = FakeTaskRepository([
        dated(1, 'today', 0),
        dated(2, 'overdue', -2),
        dated(3, 'tomorrow', 1),
        dated(4, 'in three days', 3),
        task(5, 'no date'),
        dated(6, 'done today', 0, done: true),
        dated(7, 'tomorrow too', 1),
      ]);
      vm = TaskListViewModel(repo, clock: () => DateTime(2026, 12, 22, 15));
      await vm.load();
    });

    test('Today lists overdue first, then today', () {
      expect(vm.todayOpen.map((t) => t.title), ['overdue', 'today']);
      expect(vm.todayDone.map((t) => t.title), ['done today']);
    });

    test('Upcoming groups future tasks by day', () {
      final groups = vm.upcoming;
      expect(groups.map((g) => g.day), [
        DateTime(2026, 12, 23),
        DateTime(2026, 12, 25),
      ]);
      expect(groups.first.tasks.map((t) => t.title), [
        'tomorrow',
        'tomorrow too',
      ]);
    });

    test('All keeps manual order', () {
      expect(vm.openTasks.length, 6);
      expect(vm.completedTasks.single.title, 'done today');
    });
  });

  group('ordering and bulk actions', () {
    setUp(() async {
      repo = FakeTaskRepository([
        task(1, 'a'),
        task(2, 'b'),
        task(3, 'c'),
        task(4, 'd', done: true),
      ]);
      vm = TaskListViewModel(repo);
      await vm.load();
    });

    test('move up and down change the saved order', () async {
      await vm.move(vm.openTasks[2], -1);
      expect(vm.openTasks.map((t) => t.title), ['a', 'c', 'b']);
      await vm.move(vm.openTasks[0], 1);
      expect(vm.openTasks.map((t) => t.title), ['c', 'a', 'b']);
      final saved = await repo.fetchAll();
      expect(saved.where((t) => !t.done).map((t) => t.title), ['c', 'a', 'b']);
    });

    test('moving past the ends does nothing', () async {
      await vm.move(vm.openTasks.first, -1);
      expect(vm.openTasks.map((t) => t.title), ['a', 'b', 'c']);
    });

    test('reorderOpen moves a task to its final index', () async {
      await vm.reorderOpen(0, 2); // drag "a" below "c"
      expect(vm.openTasks.map((t) => t.title), ['b', 'c', 'a']);
    });

    test('clearCompleted removes done tasks and can be undone', () async {
      final removed = await vm.clearCompleted();
      expect(vm.completedTasks, isEmpty);
      expect(removed!.count, 1);
      await vm.undo(removed.undo);
      expect(vm.completedTasks.single.title, 'd');
    });

    test('import replaces everything; export reads it back', () async {
      final json = vm.exportJson();
      await vm.importData(Snapshot(tasks: [task(9, 'imported')]));
      expect(vm.tasks.single.title, 'imported');
      await vm.importJson(json);
      expect(vm.tasks.length, 4);
    });
  });
}
