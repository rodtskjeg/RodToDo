import 'package:flutter_test/flutter_test.dart';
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

  test('delete removes the task and undoDelete brings it back', () async {
    await vm.load();
    final a = vm.tasks.first;
    await vm.delete(a);
    expect(vm.tasks.map((t) => t.title), ['b']);
    await vm.undoDelete(a);
    expect(vm.tasks.map((t) => t.title), ['a', 'b']);
    expect(repo.tasks.length, 2);
  });
}
