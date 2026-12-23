import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/ui/tasks/task_list_view_model.dart';

import '../fakes/fake_task_repository.dart';

Task task(
  int id,
  String title, {
  int? list,
  int? section,
  int? parent,
  bool done = false,
  bool today = false,
  Set<int> labels = const {},
}) => Task(
  id: id,
  title: title,
  createdAt: DateTime(2026, 12),
  sortOrder: id,
  done: done,
  listId: list,
  sectionId: section,
  parentId: parent,
  dueDate: today ? DateTime(2026, 12, 23) : null,
  labelIds: labels,
);

void main() {
  late FakeTaskRepository repo;
  late TaskListViewModel vm;

  Iterable<String> titles(Iterable<Task> tasks) => tasks.map((t) => t.title);
  Task byId(int id) => vm.tasks.firstWhere((t) => t.id == id);
  TaskList list(int id) => vm.allLists.firstWhere((l) => l.id == id);

  setUp(() async {
    repo = FakeTaskRepository(
      [
        task(1, 'inbox', today: true),
        task(2, 'venue', list: 2, section: 1, labels: {1}, today: true),
        task(3, 'offers', list: 2, section: 1, parent: 2, done: true),
        task(4, 'visit', list: 2, section: 1, parent: 2),
        task(5, 'call', list: 2, section: 1, parent: 4),
        task(6, 'date', list: 2),
        task(7, 'report', list: 3),
      ],
      const [
        TaskList(id: 1, name: 'Personal', sortOrder: 0),
        TaskList(id: 2, name: 'Party', sortOrder: 1, parentId: 1),
        TaskList(id: 3, name: 'Work', sortOrder: 2, favourite: true),
      ],
      const [
        Section(id: 1, listId: 2, name: 'Place', sortOrder: 0),
        Section(id: 2, listId: 2, name: 'Food', sortOrder: 1),
      ],
      const [Label(id: 1, name: 'phone')],
    );
    vm = TaskListViewModel(repo, clock: () => DateTime(2026, 12, 23, 9));
    await vm.load();
  });

  group('sub-tasks', () {
    test('completing a parent completes the open ones; undo reopens exactly '
        'those', () async {
      final undo = await vm.toggle(byId(2));
      expect([2, 3, 4, 5].every((id) => byId(id).done), isTrue);
      await vm.undo(undo!);
      expect(byId(2).done, isFalse);
      expect(byId(3).done, isTrue, reason: 'was done before');
      expect(byId(4).done, isFalse);
      expect(byId(5).done, isFalse);
      expect(repo.tasks.where((t) => t.done).map((t) => t.id), [3]);
    });

    test('reopening a sub-task reopens its parents', () async {
      await vm.toggle(byId(2));
      await vm.toggle(byId(5));
      expect([2, 4, 5].any((id) => byId(id).done), isFalse);
      expect(byId(3).done, isTrue);
    });

    test('a new one inherits the list and reopens its parent', () async {
      await vm.toggle(byId(2));
      final sub = await vm.addSubtask(byId(2), ' Pay ');
      expect(sub!.title, 'Pay');
      expect((sub.listId, sub.sectionId, sub.parentId), (2, 1, 2));
      expect(byId(2).done, isFalse);
      expect(await vm.addSubtask(byId(2), '  '), isNull);
    });

    test('nest four levels deep, not five', () async {
      var parent = byId(5); // level 2
      parent = (await vm.addSubtask(parent, 'level 3'))!;
      parent = (await vm.addSubtask(parent, 'level 4'))!;
      expect(vm.canAddSubtask(parent), isFalse);
      expect(await vm.addSubtask(parent, 'level 5'), isNull);
    });

    test('deleting a parent deletes them; undo restores all', () async {
      final undo = await vm.delete(byId(2));
      expect(vm.tasks.map((t) => t.id), [1, 6, 7]);
      await vm.undo(undo!);
      expect(vm.tasks.map((t) => t.id), [1, 2, 3, 4, 5, 6, 7]);
      expect(repo.tasks, hasLength(7));
    });

    test('progress counts direct sub-tasks', () {
      expect(vm.subtaskProgress(byId(2)), (1, 2));
    });

    test('stay out of All tasks; reordering never loses them', () async {
      expect(titles(vm.openTasks), ['inbox', 'venue', 'date', 'report']);
      await vm.reorderOpen(0, 3);
      expect(titles(vm.openTasks), ['venue', 'date', 'report', 'inbox']);
      expect(vm.tasks, hasLength(7));
      expect(repo.tasks.map((t) => t.sortOrder).toSet(), hasLength(7));
    });
  });

  group('moving and duplicating tasks', () {
    test('move takes sub-tasks along and drops the section', () async {
      final undo = await vm.moveTask(byId(2), listId: 3);
      for (final id in [2, 3, 4, 5]) {
        expect((byId(id).listId, byId(id).sectionId), (3, null));
      }
      await vm.undo(undo!);
      expect((byId(4).listId, byId(4).sectionId), (2, 1));
    });

    test('moving a sub-task to another list makes it a task', () async {
      await vm.moveTask(byId(4), listId: null);
      expect(byId(4).parentId, isNull);
      expect(byId(5).parentId, 4);
      expect(byId(5).listId, isNull);
    });

    test('duplicate copies open sub-tasks and labels only', () async {
      final copy = await vm.duplicateTask(byId(2));
      expect(copy!.title, 'venue');
      expect(copy.labelIds, {1});
      final subs = vm.subtasksOf(copy.id);
      expect(titles(subs), ['visit']);
      expect(titles(vm.subtasksOf(subs.single.id)), ['call']);
      expect(titles(vm.tasksIn(2, 1)), ['venue', 'venue']);
    });
  });

  group('lists', () {
    test('tree shows favourites first and sub-lists below parents', () {
      expect(
        [for (final n in vm.listTree) (n.list.name, n.depth)],
        [('Work', 0), ('Personal', 0), ('Party', 1)],
      );
    });

    test('create trims the name and refuses empty names and level 4', () async {
      final a = await vm.createList(name: ' Cake ', parentId: 2);
      expect(a!.name, 'Cake');
      expect(vm.canHoldSublists(a), isFalse);
      expect(await vm.createList(name: 'Deep', parentId: a.id), isNull);
      expect(await vm.createList(name: '  '), isNull);
    });

    test('cannot move into itself or its own sub-list', () async {
      final personal = list(1);
      expect(await vm.saveList(personal.copyWith(parentId: () => 1)), isFalse);
      expect(await vm.saveList(personal.copyWith(parentId: () => 2)), isFalse);
      expect(list(1).parentId, isNull);
      expect(vm.possibleParents(personal).map((l) => l.id), [3]);
    });

    test('archive hides tasks everywhere; restore brings them back', () async {
      await vm.archiveList(list(1));
      expect(vm.listTree.map((n) => n.list.name), ['Work']);
      expect(vm.archivedLists.map((l) => l.name), ['Personal']);
      expect(titles(vm.todayOpen), ['inbox']);
      expect(titles(vm.openTasks), ['inbox', 'report']);
      expect(vm.tasksWithLabel(1), isEmpty);
      await vm.restoreList(list(1));
      expect(titles(vm.todayOpen), ['inbox', 'venue']);
      expect(vm.archivedLists, isEmpty);
    });

    test('clearing completed tasks leaves archived ones alone', () async {
      await vm.toggle(byId(6));
      await vm.archiveList(list(2));
      await vm.toggle(byId(7));
      expect(await vm.clearCompleted(), isNotNull);
      expect(vm.tasks.map((t) => t.id), [1, 2, 3, 4, 5, 6]);
    });

    test(
      'delete removes sub-lists, sections and tasks; undo restores',
      () async {
        expect(vm.contentsOf(list(1)), (sections: 2, tasks: 5));
        final undo = await vm.deleteList(list(1));
        expect(vm.allLists.map((l) => l.id), [3]);
        expect(repo.sections, isEmpty);
        expect(vm.tasks.map((t) => t.id), [1, 7]);
        await vm.undo(undo!);
        expect(repo.lists, hasLength(3));
        expect(repo.sections, hasLength(2));
        expect(vm.tasks, hasLength(7));
      },
    );

    test('duplicate copies sections and open tasks', () async {
      await vm.toggle(byId(6));
      final copy = await vm.duplicateList(list(2), 'Party (copy)');
      expect(copy!.name, 'Party (copy)');
      expect(copy.parentId, 1);
      expect(copy.favourite, isFalse);
      final sections = vm.sectionsOf(copy.id);
      expect(sections.map((s) => s.name), ['Place', 'Food']);
      expect(titles(vm.tasksIn(copy.id, sections.first.id)), ['venue']);
      expect(vm.tasksIn(copy.id, null), isEmpty, reason: 'done stays out');
      expect(vm.openCount(copy.id), 1);
    });
  });

  group('sections', () {
    test('add, rename, fold and reorder', () async {
      final s = await vm.addSection(2, ' Music ');
      expect(s!.name, 'Music');
      await vm.saveSection(s.copyWith(name: 'Songs', folded: true));
      await vm.moveSection(s, -1);
      expect(vm.sectionsOf(2).map((x) => x.name), ['Place', 'Songs', 'Food']);
      expect(vm.sectionsOf(2)[1].folded, isTrue);
      expect(await vm.addSection(2, ''), isNull);
    });

    test('delete takes its tasks; undo restores both', () async {
      final place = vm.sectionsOf(2).first;
      final undo = await vm.deleteSection(place);
      expect(vm.tasks.map((t) => t.id), [1, 6, 7]);
      await vm.undo(undo!);
      expect(vm.sectionsOf(2), hasLength(2));
      expect(vm.tasks, hasLength(7));
    });
  });

  group('labels', () {
    test('names are unique, ignoring case', () async {
      final same = await vm.createLabel(' PHONE ');
      expect(same!.id, 1);
      final other = await vm.createLabel('Дом');
      expect((await vm.createLabel('дом'))!.id, other!.id);
      expect(await vm.renameLabel(other, 'Phone'), isFalse);
      expect(await vm.renameLabel(other, 'ДОМ'), isTrue);
      expect(vm.labels.map((l) => l.name), ['phone', 'ДОМ']);
    });

    test('delete keeps the tasks; undo puts the label back', () async {
      final undo = await vm.deleteLabel(vm.labels.single);
      expect(byId(2).labelIds, isEmpty);
      await vm.undo(undo!);
      expect(titles(vm.tasksWithLabel(1)), ['venue']);
    });
  });

  test('a failed save changes nothing and reports the error', () async {
    repo.failNext = true;
    expect(await vm.deleteList(list(1)), isNull);
    expect(vm.allLists, hasLength(3));
    expect(vm.tasks, hasLength(7));
    expect(vm.takeError(), TaskError.saveFailed);
  });
}
