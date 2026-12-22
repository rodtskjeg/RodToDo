import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/db/app_database.dart';
import 'package:to_do_app/data/repositories/drift_task_repository.dart';
import 'package:to_do_app/data/repositories/task_repository.dart';
import 'package:to_do_app/domain/task.dart';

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
      TaskDraft(title: 'second', dueDate: due, note: 'n', highPriority: true),
    );

    final all = await repo.fetchAll();
    expect(all.map((t) => t.title), ['first', 'second']);
    expect(all[1].dueDate, due);
    expect(all[1].note, 'n');
    expect(all[1].highPriority, isTrue);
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

  test('reorder saves the new order', () async {
    final a = await repo.add(const TaskDraft(title: 'a'));
    final b = await repo.add(const TaskDraft(title: 'b'));
    final c = await repo.add(const TaskDraft(title: 'c'));
    await repo.reorder([c.id, a.id, b.id]);
    expect((await repo.fetchAll()).map((t) => t.title), ['c', 'a', 'b']);
  });

  test('deleteCompleted removes and returns only done tasks', () async {
    final a = await repo.add(const TaskDraft(title: 'a'));
    await repo.add(const TaskDraft(title: 'b'));
    await repo.update(a.copyWith(done: true));

    final removed = await repo.deleteCompleted();
    expect(removed.single.title, 'a');
    expect((await repo.fetchAll()).single.title, 'b');
  });

  test('replaceAll swaps the whole list', () async {
    await repo.add(const TaskDraft(title: 'old'));
    await repo.replaceAll([
      Task(id: 7, title: 'new', createdAt: DateTime(2026), sortOrder: 0),
    ]);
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
}
