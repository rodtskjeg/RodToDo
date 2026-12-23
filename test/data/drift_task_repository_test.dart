import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/db/app_database.dart';
import 'package:to_do_app/data/repositories/drift_task_repository.dart';
import 'package:to_do_app/data/repositories/task_repository.dart';
import 'package:to_do_app/data/task_json.dart';
import 'package:to_do_app/domain/extras.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/domain/task_query.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftTaskRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftTaskRepository(db);
  });
  tearDown(() => db.close());

  test('add appends tasks in order and keeps all fields', () async {
    final due = DateTime(2026, 12, 24);
    await repo.add(const TaskDraft(title: 'first'));
    await repo.add(
      TaskDraft(
        title: 'second',
        dueDate: due,
        note: 'n',
        priority: Priority.high,
      ),
    );

    final all = await repo.fetchAll();
    expect(all.map((t) => t.title), ['first', 'second']);
    expect(all[1].dueDate, due);
    expect(all[1].note, 'n');
    expect(all[1].priority, Priority.high);
    expect(all[0].sortOrder, lessThan(all[1].sortOrder));
  });

  test('update, delete and restore keep the id', () async {
    final t = await repo.add(const TaskDraft(title: 'a'));
    await repo.update(t.copyWith(done: true, title: 'b'));
    expect((await repo.fetchAll()).single.title, 'b');

    await repo.delete(t.id);
    expect(await repo.fetchAll(), isEmpty);

    await repo.restore(t);
    expect((await repo.fetchAll()).single.id, t.id);
  });

  test('replaceAll swaps the whole list', () async {
    await repo.add(const TaskDraft(title: 'old'));
    await repo.replaceAll(
      Snapshot(
        tasks: [
          Task(id: 7, title: 'new', createdAt: DateTime(2026), sortOrder: 0),
        ],
      ),
    );
    final all = await repo.fetchAll();
    expect(all.single.id, 7);
    expect(all.single.title, 'new');
  });

  test('failures surface as StorageException', () async {
    // An empty title breaks the column's length rule.
    expect(
      repo.add(const TaskDraft(title: '')),
      throwsA(isA<StorageException>()),
    );
  });

  group('organise', () {
    test('lists, sections and labels round-trip', () async {
      final home = await repo.addList(name: 'Home', color: ListColor.mint);
      final attic = await repo.addList(
        name: 'Attic',
        color: ListColor.rose,
        parentId: home.id,
        favourite: true,
      );
      final section = await repo.addSection(listId: attic.id, name: 'Boxes');
      final heavy = await repo.addLabel('heavy');
      final task = await repo.add(
        TaskDraft(
          title: 'Carry the box',
          priority: Priority.medium,
          listId: attic.id,
          sectionId: section.id,
          labelIds: {heavy.id},
        ),
      );
      final sub = await repo.add(
        TaskDraft(title: 'Find gloves', parentId: task.id),
      );

      final data = await repo.fetchSnapshot();
      expect(data.lists, [home, attic]);
      expect(data.sections, [section]);
      expect(data.labels, [heavy]);
      expect(data.tasks, [task, sub]);
      expect(data.tasks.first.labelIds, {heavy.id});
      expect(attic.sortOrder, greaterThan(home.sortOrder));
    });

    test('update and restore keep the labels', () async {
      final a = await repo.addLabel('a'), b = await repo.addLabel('b');
      final t = await repo.add(TaskDraft(title: 't', labelIds: {a.id, b.id}));
      await repo.update(t.copyWith(labelIds: {b.id}));
      expect((await repo.fetchAll()).single.labelIds, {b.id});
      await repo.delete(t.id);
      await repo.restore(t);
      expect((await repo.fetchAll()).single.labelIds, {a.id, b.id});
    });

    test('apply saves and deletes together', () async {
      final list = await repo.addList(name: 'Old', color: ListColor.blue);
      final gone = await repo.add(const TaskDraft(title: 'gone'));
      final kept = await repo.add(const TaskDraft(title: 'kept'));
      await repo.apply(
        Changes(
          saveLists: [list.copyWith(name: 'New')],
          saveTasks: [kept.copyWith(listId: () => list.id)],
          deleteTasks: {gone.id},
        ),
      );
      final data = await repo.fetchSnapshot();
      expect(data.lists.single.name, 'New');
      expect(data.tasks.single.title, 'kept');
      expect(data.tasks.single.listId, list.id);
    });

    test('a failing apply changes nothing', () async {
      final t = await repo.add(const TaskDraft(title: 'safe'));
      final list = await repo.addList(name: 'Safe', color: ListColor.blue);
      await expectLater(
        repo.apply(
          Changes(
            deleteLists: {list.id},
            saveTasks: [
              t.copyWith(title: 'changed'),
              t.copyWith(id: 99, title: ''), // breaks the length rule
            ],
          ),
        ),
        throwsA(isA<StorageException>()),
      );
      final data = await repo.fetchSnapshot();
      expect(data.tasks, [t]);
      expect(data.lists, [list]);
    });
  });

  test('filters and planned details survive storage and import', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTaskRepository(db);
    const filter = SavedFilter(
      id: 5,
      name: 'Calls',
      query: TaskQuery(text: 'call', priorities: {Priority.high}),
      sortOrder: 0,
    );
    await repo.apply(const Changes(saveFilters: [filter]));
    final task = await repo.add(
      TaskDraft(
        title: 'x',
        dueDate: DateTime(2026, 12, 24),
        dueTime: 540,
        duration: 30,
        deadline: DateTime(2026, 12, 31),
        repeat: Repeat.workdays,
        reminders: const {0, 10},
      ),
    );
    final done = Completion(
      id: 6,
      taskId: 99,
      title: 'gone',
      at: DateTime(2026, 12, 1, 8),
    );
    final comment = Comment(
      id: 7,
      taskId: task.id,
      createdAt: DateTime(2026, 12, 2),
      text: 'hi',
      file: '1.pdf',
      fileName: 'a.pdf',
    );
    const template = ListTemplate(id: 8, name: 'Trip', content: '- Pack');
    await repo.apply(
      Changes(
        saveCompletions: [done],
        saveComments: [comment],
        saveTemplates: const [template],
      ),
    );
    final before = await repo.fetchSnapshot();
    expect(before.filters, [filter]);
    expect(before.tasks, [task]);
    final json = TaskJson.encode(before, exportedAt: DateTime(2026));
    await repo.replaceAll(TaskJson.decode(json));
    final after = await repo.fetchSnapshot();
    expect(after.filters, [filter]);
    expect(after.completions, [done]);
    expect(after.comments, [comment]);
    expect(after.templates, [template]);
    expect(after.tasks, [task]);
    await repo.apply(const Changes(deleteFilters: {5}));
    expect((await repo.fetchSnapshot()).filters, isEmpty);
  });
}
