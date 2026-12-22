import 'package:drift/drift.dart';

import '../../domain/task.dart';
import '../db/app_database.dart';
import 'task_repository.dart';

class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(this._db);

  final AppDatabase _db;

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException(e);
    }
  }

  static Task _toTask(TaskRow r) => Task(
    id: r.id,
    title: r.title,
    done: r.done,
    createdAt: r.createdAt,
    sortOrder: r.sortOrder,
    dueDate: r.dueDate,
    note: r.note,
    highPriority: r.highPriority,
  );

  static TasksCompanion _toCompanion(Task t) => TasksCompanion(
    id: Value(t.id),
    title: Value(t.title),
    done: Value(t.done),
    createdAt: Value(t.createdAt),
    sortOrder: Value(t.sortOrder),
    dueDate: Value(t.dueDate),
    note: Value(t.note),
    highPriority: Value(t.highPriority),
  );

  @override
  Future<List<Task>> fetchAll() => _guard(() async {
    final query = _db.select(_db.tasks)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return (await query.get()).map(_toTask).toList();
  });

  @override
  Future<Task> add(TaskDraft draft) => _guard(() async {
    final maxOrder = _db.tasks.sortOrder.max();
    final row =
        await (_db.selectOnly(_db.tasks)..addColumns([maxOrder])).getSingle();
    final next = (row.read(maxOrder) ?? -1) + 1;
    final id = await _db
        .into(_db.tasks)
        .insert(
          TasksCompanion.insert(
            title: draft.title,
            createdAt: DateTime.now(),
            sortOrder: next,
            dueDate: Value(draft.dueDate),
            note: Value(draft.note),
            highPriority: Value(draft.highPriority),
          ),
        );
    final inserted =
        await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(id))).getSingle();
    return _toTask(inserted);
  });

  @override
  Future<void> update(Task task) => _guard(() async {
    await _db.update(_db.tasks).replace(_toCompanion(task));
  });

  @override
  Future<void> delete(int id) => _guard(() async {
    await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
  });

  @override
  Future<void> restore(Task task) => _guard(() async {
    await _db.into(_db.tasks).insertOnConflictUpdate(_toCompanion(task));
  });

  @override
  Future<void> reorder(List<int> ids) => _guard(() async {
    await _db.transaction(() async {
      for (var i = 0; i < ids.length; i++) {
        await (_db.update(_db.tasks)..where(
          (t) => t.id.equals(ids[i]),
        )).write(TasksCompanion(sortOrder: Value(i)));
      }
    });
  });

  @override
  Future<List<Task>> deleteCompleted() => _guard(() async {
    return _db.transaction(() async {
      final done =
          await (_db.select(_db.tasks)
            ..where((t) => t.done.equals(true))).get();
      await (_db.delete(_db.tasks)..where((t) => t.done.equals(true))).go();
      return done.map(_toTask).toList();
    });
  });

  @override
  Future<void> replaceAll(List<Task> tasks) => _guard(() async {
    await _db.transaction(() async {
      await _db.delete(_db.tasks).go();
      await _db.batch(
        (b) => b.insertAll(_db.tasks, tasks.map(_toCompanion).toList()),
      );
    });
  });
}
