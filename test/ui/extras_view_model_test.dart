import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/extras.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/tasks/task_list_view_model.dart';

import '../fakes/fake_task_repository.dart';

void main() {
  final today = DateTime(2026, 12, 23);
  late FakeTaskRepository repo;
  late TaskListViewModel vm;

  setUp(() async {
    Task task(int id, {int? parent, int? section, Repeat? repeat}) => Task(
      id: id,
      title: 'Task $id',
      createdAt: today,
      sortOrder: id,
      listId: 1,
      sectionId: section,
      parentId: parent,
      dueDate: today,
      repeat: repeat,
    );
    repo = FakeTaskRepository(
      [
        task(1),
        task(2, parent: 1),
        task(3, section: 1, repeat: const Repeat(unit: RepeatUnit.day)),
      ],
      const [TaskList(id: 1, name: 'Home', sortOrder: 0)],
      const [Section(id: 1, listId: 1, name: 'Daily', sortOrder: 0)],
    );
    vm = TaskListViewModel(repo, clock: () => DateTime(2026, 12, 23, 9));
    await vm.load();
  });

  test('completing is recorded, undo and reopening take it back', () async {
    final undo = await vm.toggle(vm.taskById(1)!);
    expect(repo.completions.map((c) => c.title), ['Task 1', 'Task 2']);
    await vm.undo(undo!);
    expect(repo.completions, isEmpty);
    await vm.toggle(vm.taskById(3)!);
    await vm.toggle(vm.taskById(3)!);
    expect(repo.completions, hasLength(2), reason: 'every round counts');
    await vm.toggle(vm.taskById(1)!);
    await vm.toggle(vm.taskById(1)!);
    expect(repo.completions, hasLength(3), reason: 'sub-task 2 stays done');
  });

  test(
    'completing several records each once; history outlives tasks',
    () async {
      await vm.completeAll(vm.tasks);
      expect(repo.completions.map((c) => c.taskId).toSet(), {1, 2, 3});
      expect(repo.completions, hasLength(3));
      await vm.deleteAll(vm.tasks);
      expect(vm.history, hasLength(3));
      await vm.clearHistory();
      expect(repo.completions, isEmpty);
    },
  );

  test('comments go with their task and come back with undo', () async {
    final t = vm.taskById(2)!;
    expect(await vm.addComment(t, text: '  '), isFalse);
    await vm.addComment(t, text: ' Ask Bob ');
    await vm.addComment(t, file: '1.jpg', fileName: 'plan.jpg');
    expect(vm.commentsOf(2).first.text, 'Ask Bob');
    expect(vm.commentsOf(2).last.isImage, isTrue);
    final undo = await vm.delete(vm.taskById(1)!);
    expect(repo.comments, isEmpty);
    await vm.undo(undo!);
    expect(repo.comments, hasLength(2));
    expect(vm.attachedFiles, {'1.jpg'});
  });

  test('a list becomes a template and a new list again', () async {
    final template = (await vm.saveAsTemplate(vm.listById(1)!, 'Home'))!;
    expect(template.content, '- Task 1\n  - Task 2\n# Daily\n- Task 3');
    final list = (await vm.useTemplate(template))!;
    final loose = vm.tasksIn(list.id, null).single;
    expect(loose.title, 'Task 1');
    expect(loose.dueDate, isNull);
    expect(vm.subtasksOf(loose.id).single.title, 'Task 2');
    final section = vm.sectionsOf(list.id).single;
    expect(vm.tasksIn(list.id, section.id).single.title, 'Task 3');
  });

  test('odd template lines are skipped, wild indents are limited', () async {
    final list = (await vm.useTemplate(
      const ListTemplate(
        id: 0,
        name: 'x',
        content: '\n        - A\nnote\n# \n- ',
      ),
    ))!;
    expect(vm.tasksIn(list.id, null).single.title, 'A');
  });

  test('progress and streak', () {
    Completion c(int daysAgo) => Completion(
      id: 1,
      taskId: 1,
      title: 'x',
      at: DateTime(2026, 12, 23 - daysAgo, 23, 59),
    );
    Progress p(List<int> days, int goal) =>
        Progress(days.map(c), DateTime(2026, 12, 23, 9), goal);
    expect(p([1, 1, 2, 2, 4, 4], 2).streak, 2, reason: 'today is still open');
    expect(p([0, 0, 1, 1], 2).streak, 2);
    expect(p([0], 0).streak, 0);
    expect(p([0, 0, 6, 7], 1).week.map((d) => d.$2), [1, 0, 0, 0, 0, 0, 2]);
  });
}
