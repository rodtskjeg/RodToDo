import 'package:drift/drift.dart';

import '../../domain/extras.dart';
import '../../domain/organise.dart';
import '../../domain/repeat.dart';
import '../../domain/task.dart';
import '../../domain/task_query.dart';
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

  // ---- mapping -----------------------------------------------------------

  static Task _toTask(TaskRow r, Set<int> labelIds) => Task(
    id: r.id,
    title: r.title,
    done: r.done,
    createdAt: r.createdAt,
    sortOrder: r.sortOrder,
    dueDate: r.dueDate,
    dueTime: r.dueTime,
    duration: r.duration,
    deadline: r.deadline,
    repeat: Repeat.tryDecode(r.repeat),
    reminders: {...r.reminders.split(',').map(int.tryParse).nonNulls},
    note: r.note,
    priority: r.priority,
    listId: r.listId,
    sectionId: r.sectionId,
    parentId: r.parentId,
    labelIds: labelIds,
  );

  static TasksCompanion _task(Task t) => TasksCompanion(
    id: Value(t.id),
    title: Value(t.title),
    done: Value(t.done),
    createdAt: Value(t.createdAt),
    sortOrder: Value(t.sortOrder),
    dueDate: Value(t.dueDate),
    dueTime: Value(t.dueTime),
    duration: Value(t.duration),
    deadline: Value(t.deadline),
    repeat: Value(t.repeat?.encode()),
    reminders: Value((t.reminders.toList()..sort()).join(',')),
    note: Value(t.note),
    priority: Value(t.priority),
    listId: Value(t.listId),
    sectionId: Value(t.sectionId),
    parentId: Value(t.parentId),
  );

  static TaskList _toList(ListRow r) => TaskList(
    id: r.id,
    name: r.name,
    color: r.color,
    parentId: r.parentId,
    favourite: r.favourite,
    archived: r.archived,
    sortOrder: r.sortOrder,
  );

  static ListsCompanion _list(TaskList l) => ListsCompanion(
    id: Value(l.id),
    name: Value(l.name),
    color: Value(l.color),
    parentId: Value(l.parentId),
    favourite: Value(l.favourite),
    archived: Value(l.archived),
    sortOrder: Value(l.sortOrder),
  );

  static Section _toSection(SectionRow r) => Section(
    id: r.id,
    listId: r.listId,
    name: r.name,
    folded: r.folded,
    sortOrder: r.sortOrder,
  );

  static SectionsCompanion _section(Section s) => SectionsCompanion(
    id: Value(s.id),
    listId: Value(s.listId),
    name: Value(s.name),
    folded: Value(s.folded),
    sortOrder: Value(s.sortOrder),
  );

  static LabelsCompanion _label(Label l) =>
      LabelsCompanion(id: Value(l.id), name: Value(l.name));

  static FiltersCompanion _filter(SavedFilter f) => FiltersCompanion(
    id: Value(f.id),
    name: Value(f.name),
    query: Value(f.query.encode()),
    sortOrder: Value(f.sortOrder),
  );

  static CompletionsCompanion _completion(Completion c) => CompletionsCompanion(
    id: Value(c.id),
    taskId: Value(c.taskId),
    title: Value(c.title),
    at: Value(c.at),
  );

  static CommentsCompanion _comment(Comment c) => CommentsCompanion(
    id: Value(c.id),
    taskId: Value(c.taskId),
    createdAt: Value(c.createdAt),
    content: Value(c.text),
    file: Value(c.file),
    fileName: Value(c.fileName),
  );

  static TemplatesCompanion _template(ListTemplate t) => TemplatesCompanion(
    id: Value(t.id),
    name: Value(t.name),
    content: Value(t.content),
  );

  // ---- shared steps ------------------------------------------------------

  Future<List<Task>> _withLabels(List<TaskRow> rows) async {
    final labels = <int, Set<int>>{};
    for (final link in await _db.select(_db.taskLabels).get()) {
      labels.putIfAbsent(link.taskId, () => {}).add(link.labelId);
    }
    return [for (final r in rows) _toTask(r, labels[r.id] ?? const {})];
  }

  Future<int> _nextOrder(
    TableInfo<Table, dynamic> table,
    GeneratedColumn<int> order,
  ) async {
    final max = order.max();
    final row = await (_db.selectOnly(table)..addColumns([max])).getSingle();
    return (row.read(max) ?? -1) + 1;
  }

  Future<void> _setLabels(int taskId, Set<int> labelIds) async {
    await (_db.delete(
      _db.taskLabels,
    )..where((x) => x.taskId.equals(taskId))).go();
    for (final id in labelIds) {
      await _db
          .into(_db.taskLabels)
          .insert(TaskLabelsCompanion.insert(taskId: taskId, labelId: id));
    }
  }

  Future<void> _saveTask(Task t) async {
    await _db.into(_db.tasks).insertOnConflictUpdate(_task(t));
    await _setLabels(t.id, t.labelIds);
  }

  Future<void> _deleteTasks(Iterable<int> ids) async {
    await (_db.delete(_db.taskLabels)..where((x) => x.taskId.isIn(ids))).go();
    await (_db.delete(_db.tasks)..where((x) => x.id.isIn(ids))).go();
  }

  // ---- reading -----------------------------------------------------------

  @override
  Future<List<Task>> fetchAll() => _guard(() async {
    final query = _db.select(_db.tasks)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return _withLabels(await query.get());
  });

  @override
  Future<Snapshot> fetchSnapshot() => _guard(
    () => _db.transaction(() async {
      final lists =
          await (_db.select(_db.lists)..orderBy([
                (x) => OrderingTerm.asc(x.sortOrder),
                (x) => OrderingTerm.asc(x.id),
              ]))
              .get();
      final sections =
          await (_db.select(_db.sections)..orderBy([
                (x) => OrderingTerm.asc(x.sortOrder),
                (x) => OrderingTerm.asc(x.id),
              ]))
              .get();
      final labels = await (_db.select(
        _db.labels,
      )..orderBy([(x) => OrderingTerm.asc(x.id)])).get();
      final filters =
          await (_db.select(_db.filters)..orderBy([
                (x) => OrderingTerm.asc(x.sortOrder),
                (x) => OrderingTerm.asc(x.id),
              ]))
              .get();
      return Snapshot(
        completions: [
          for (final c in await _db.select(_db.completions).get())
            Completion(id: c.id, taskId: c.taskId, title: c.title, at: c.at),
        ],
        comments: [
          for (final c in await _db.select(_db.comments).get())
            Comment(
              id: c.id,
              taskId: c.taskId,
              createdAt: c.createdAt,
              text: c.content,
              file: c.file,
              fileName: c.fileName,
            ),
        ],
        templates: [
          for (final t in await _db.select(_db.templates).get())
            ListTemplate(id: t.id, name: t.name, content: t.content),
        ],
        filters: [
          for (final f in filters)
            SavedFilter(
              id: f.id,
              name: f.name,
              query: TaskQuery.decode(f.query),
              sortOrder: f.sortOrder,
            ),
        ],
        lists: lists.map(_toList).toList(),
        sections: sections.map(_toSection).toList(),
        labels: [for (final l in labels) Label(id: l.id, name: l.name)],
        tasks: await fetchAll(),
      );
    }),
  );

  // ---- adding ------------------------------------------------------------

  @override
  Future<Task> add(TaskDraft draft) => _guard(
    () => _db.transaction(() async {
      // Id 0 is only a placeholder; the database picks the real one.
      final task = draft.toTask(
        id: 0,
        createdAt: DateTime.now(),
        sortOrder: await _nextOrder(_db.tasks, _db.tasks.sortOrder),
      );
      final row = await _db
          .into(_db.tasks)
          .insertReturning(_task(task).copyWith(id: const Value.absent()));
      await _setLabels(row.id, draft.labelIds);
      return _toTask(row, draft.labelIds);
    }),
  );

  @override
  Future<TaskList> addList({
    required String name,
    required ListColor color,
    int? parentId,
    bool favourite = false,
  }) => _guard(
    () => _db.transaction(() async {
      final row = await _db
          .into(_db.lists)
          .insertReturning(
            ListsCompanion.insert(
              name: name,
              color: color,
              parentId: Value(parentId),
              favourite: Value(favourite),
              sortOrder: await _nextOrder(_db.lists, _db.lists.sortOrder),
            ),
          );
      return _toList(row);
    }),
  );

  @override
  Future<Section> addSection({required int listId, required String name}) =>
      _guard(
        () => _db.transaction(() async {
          final row = await _db
              .into(_db.sections)
              .insertReturning(
                SectionsCompanion.insert(
                  listId: listId,
                  name: name,
                  sortOrder: await _nextOrder(
                    _db.sections,
                    _db.sections.sortOrder,
                  ),
                ),
              );
          return _toSection(row);
        }),
      );

  @override
  Future<Label> addLabel(String name) => _guard(() async {
    final row = await _db
        .into(_db.labels)
        .insertReturning(LabelsCompanion.insert(name: name));
    return Label(id: row.id, name: row.name);
  });

  // ---- changing ----------------------------------------------------------

  @override
  Future<void> apply(Changes changes) => _guard(
    () => _db.transaction(() async {
      await _deleteTasks(changes.deleteTasks);
      await (_db.delete(
        _db.taskLabels,
      )..where((x) => x.labelId.isIn(changes.deleteLabels))).go();
      await (_db.delete(
        _db.labels,
      )..where((x) => x.id.isIn(changes.deleteLabels))).go();
      await (_db.delete(
        _db.sections,
      )..where((x) => x.id.isIn(changes.deleteSections))).go();
      await (_db.delete(
        _db.lists,
      )..where((x) => x.id.isIn(changes.deleteLists))).go();
      await (_db.delete(
        _db.filters,
      )..where((x) => x.id.isIn(changes.deleteFilters))).go();
      await (_db.delete(
        _db.completions,
      )..where((x) => x.id.isIn(changes.deleteCompletions))).go();
      for (final x in changes.saveCompletions) {
        await _db.into(_db.completions).insertOnConflictUpdate(_completion(x));
      }
      await (_db.delete(
        _db.comments,
      )..where((x) => x.id.isIn(changes.deleteComments))).go();
      for (final x in changes.saveComments) {
        await _db.into(_db.comments).insertOnConflictUpdate(_comment(x));
      }
      await (_db.delete(
        _db.templates,
      )..where((x) => x.id.isIn(changes.deleteTemplates))).go();
      for (final x in changes.saveTemplates) {
        await _db.into(_db.templates).insertOnConflictUpdate(_template(x));
      }
      for (final f in changes.saveFilters) {
        await _db.into(_db.filters).insertOnConflictUpdate(_filter(f));
      }
      for (final l in changes.saveLists) {
        await _db.into(_db.lists).insertOnConflictUpdate(_list(l));
      }
      for (final s in changes.saveSections) {
        await _db.into(_db.sections).insertOnConflictUpdate(_section(s));
      }
      for (final l in changes.saveLabels) {
        await _db.into(_db.labels).insertOnConflictUpdate(_label(l));
      }
      for (final t in changes.saveTasks) {
        await _saveTask(t);
      }
    }),
  );

  @override
  Future<void> update(Task task) => apply(Changes(saveTasks: [task]));

  @override
  Future<void> delete(int id) => apply(Changes(deleteTasks: {id}));

  @override
  Future<void> restore(Task task) => apply(Changes(saveTasks: [task]));

  @override
  Future<void> replaceAll(Snapshot data) => _guard(
    () => _db.transaction(() async {
      for (final table in [
        _db.taskLabels,
        _db.tasks,
        _db.labels,
        _db.sections,
        _db.lists,
        _db.filters,
        _db.completions,
        _db.comments,
        _db.templates,
      ]) {
        await _db.delete(table as TableInfo<Table, dynamic>).go();
      }
      await _db.batch((b) {
        b.insertAll(
          _db.completions,
          data.completions.map(_completion).toList(),
        );
        b.insertAll(_db.comments, data.comments.map(_comment).toList());
        b.insertAll(_db.templates, data.templates.map(_template).toList());
        b.insertAll(_db.filters, data.filters.map(_filter).toList());
        b.insertAll(_db.lists, data.lists.map(_list).toList());
        b.insertAll(_db.sections, data.sections.map(_section).toList());
        b.insertAll(_db.labels, data.labels.map(_label).toList());
        b.insertAll(_db.tasks, data.tasks.map(_task).toList());
        b.insertAll(_db.taskLabels, [
          for (final t in data.tasks)
            for (final id in t.labelIds)
              TaskLabelsCompanion.insert(taskId: t.id, labelId: id),
        ]);
      });
    }),
  );
}
