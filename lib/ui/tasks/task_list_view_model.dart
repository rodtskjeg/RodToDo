import 'dart:math' show max;

import 'package:flutter/foundation.dart';

import '../../data/repositories/task_repository.dart';
import '../../data/task_json.dart';
import '../../domain/organise.dart';
import '../../domain/task.dart';

part 'organise_actions.dart';

/// Errors the UI shows once, for example in a snackbar.
enum TaskError { saveFailed }

/// The three tabs of the home screen.
enum TaskView { today, upcoming, lists }

/// Tasks due on one future day, for the Upcoming view.
class DayGroup {
  const DayGroup(this.day, this.tasks);
  final DateTime day;
  final List<Task> tasks;
}

/// Holds the task list for the UI and saves every change through the
/// [TaskRepository]. Changes show at once; a failed save is reverted.
class TaskListViewModel extends ChangeNotifier {
  TaskListViewModel(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskRepository _repo;
  final DateTime Function() _clock;

  /// Today's date without time of day.
  DateTime get today {
    final n = _clock();
    return DateTime(n.year, n.month, n.day);
  }

  List<Task> _tasks = const [];
  List<TaskList> _lists = const [];
  List<Section> _sections = const [];
  List<Label> _labels = const [];
  bool _isLoading = true;
  Object? _loadError;
  TaskError? _pendingError;

  /// Highest id seen so far. Copies get ids above it, so an id that Undo may
  /// bring back is never reused.
  int _maxId = 0;

  /// Every stored task, including sub-tasks and archived ones.
  List<Task> get tasks => _tasks;

  /// Tasks outside the archive.
  Iterable<Task> get _visible {
    final hidden = _archivedListIds;
    return hidden.isEmpty
        ? _tasks
        : _tasks.where((t) => !hidden.contains(t.listId));
  }

  /// Open and completed tasks of all lists, without sub-tasks.
  List<Task> get openTasks =>
      _visible.where((t) => !t.done && t.parentId == null).toList();
  List<Task> get completedTasks =>
      _visible.where((t) => t.done && t.parentId == null).toList();

  TaskView _view = TaskView.today;
  TaskView get view => _view;
  set view(TaskView v) {
    if (v == _view) return;
    _view = v;
    notifyListeners();
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Open tasks due today or earlier: overdue first, then manual order.
  List<Task> get todayOpen {
    final t = today;
    final list = _visible
        .where(
          (x) => !x.done && x.dueDate != null && !_day(x.dueDate!).isAfter(t),
        )
        .toList();
    list.sort((a, b) {
      final ao = _day(a.dueDate!).isBefore(t),
          bo = _day(b.dueDate!).isBefore(t);
      if (ao != bo) return ao ? -1 : 1;
      if (ao) {
        final c = a.dueDate!.compareTo(b.dueDate!);
        if (c != 0) return c;
      }
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return list;
  }

  /// Tasks due today that are already done.
  List<Task> get todayDone => _visible
      .where((x) => x.done && x.dueDate != null && _day(x.dueDate!) == today)
      .toList();

  /// Open tasks due after today, grouped by day.
  List<DayGroup> get upcoming {
    final t = today;
    final future =
        _visible
            .where(
              (x) =>
                  !x.done && x.dueDate != null && _day(x.dueDate!).isAfter(t),
            )
            .toList()
          ..sort((a, b) {
            final c = _day(a.dueDate!).compareTo(_day(b.dueDate!));
            return c != 0 ? c : a.sortOrder.compareTo(b.sortOrder);
          });
    final groups = <DayGroup>[];
    for (final task in future) {
      final d = _day(task.dueDate!);
      if (groups.isEmpty || groups.last.day != d) {
        groups.add(DayGroup(d, [task]));
      } else {
        groups.last.tasks.add(task);
      }
    }
    return groups;
  }

  bool get isLoading => _isLoading;
  Object? get loadError => _loadError;

  /// Returns the last error once, then null.
  TaskError? takeError() {
    final e = _pendingError;
    _pendingError = null;
    return e;
  }

  Snapshot get _snapshot => Snapshot(
    lists: _lists,
    sections: _sections,
    labels: _labels,
    tasks: _tasks,
  );

  void _use(Snapshot data) {
    _lists = data.lists;
    _sections = data.sections;
    _labels = data.labels;
    _tasks = data.tasks;
    _seen(_lists.map((x) => x.id));
    _seen(_sections.map((x) => x.id));
    _seen(_labels.map((x) => x.id));
    _seen(_tasks.map((x) => x.id));
  }

  void _seen(Iterable<int> ids) {
    for (final id in ids) {
      if (id > _maxId) _maxId = id;
    }
  }

  void _changed() => notifyListeners();

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      _use(await _repo.fetchSnapshot());
    } on StorageException catch (e) {
      _loadError = e;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Adds a task. Returns false when the title is empty or saving failed.
  Future<bool> add(TaskDraft draft) async {
    final title = draft.title.trim();
    if (title.isEmpty) return false;
    try {
      final created = await _repo.add(
        TaskDraft(
          title: title,
          dueDate: draft.dueDate,
          note: draft.note,
          priority: draft.priority,
          listId: draft.listId,
          sectionId: draft.sectionId,
          parentId: draft.parentId,
          labelIds: draft.labelIds,
        ),
      );
      _tasks = [..._tasks, created];
      _seen([created.id]);
      notifyListeners();
      return true;
    } on StorageException {
      _fail();
      return false;
    }
  }

  /// Runs [changes] and shows them at once. Returns the changes that undo
  /// them, or null when saving failed and everything was put back.
  Future<Changes?> _commit(Changes changes) async {
    final before = _snapshot;
    final undo = Changes(
      saveLists: _old(_lists, changes.saveLists, changes.deleteLists, _listId),
      saveSections: _old(
        _sections,
        changes.saveSections,
        changes.deleteSections,
        _sectionId,
      ),
      saveLabels: _old(
        _labels,
        changes.saveLabels,
        changes.deleteLabels,
        _labelId,
      ),
      saveTasks: _old(_tasks, changes.saveTasks, changes.deleteTasks, _taskId),
      deleteLists: _new(_lists, changes.saveLists, _listId),
      deleteSections: _new(_sections, changes.saveSections, _sectionId),
      deleteLabels: _new(_labels, changes.saveLabels, _labelId),
      deleteTasks: _new(_tasks, changes.saveTasks, _taskId),
    );
    _lists = _merge(_lists, changes.saveLists, changes.deleteLists, _listId)
      ..sort((a, b) => _byOrder(a.sortOrder, b.sortOrder, a.id, b.id));
    _sections = _merge(
      _sections,
      changes.saveSections,
      changes.deleteSections,
      _sectionId,
    )..sort((a, b) => _byOrder(a.sortOrder, b.sortOrder, a.id, b.id));
    _labels = _merge(
      _labels,
      changes.saveLabels,
      changes.deleteLabels,
      _labelId,
    );
    _tasks = _merge(_tasks, changes.saveTasks, changes.deleteTasks, _taskId)
      ..sort((a, b) => _byOrder(a.sortOrder, b.sortOrder, a.id, b.id));
    notifyListeners();
    try {
      await _repo.apply(changes);
      return undo;
    } on StorageException {
      _use(before);
      _fail();
      return null;
    }
  }

  static int _listId(TaskList x) => x.id;
  static int _sectionId(Section x) => x.id;
  static int _labelId(Label x) => x.id;
  static int _taskId(Task x) => x.id;

  static int _byOrder(int a, int b, int idA, int idB) =>
      a != b ? a.compareTo(b) : idA.compareTo(idB);

  /// Current versions of everything about to change or go.
  static List<T> _old<T>(
    List<T> all,
    List<T> saved,
    Set<int> deleted,
    int Function(T) id,
  ) {
    final ids = {...saved.map(id), ...deleted};
    return all.where((x) => ids.contains(id(x))).toList();
  }

  /// Ids in [saved] that do not exist yet.
  static Set<int> _new<T>(List<T> all, List<T> saved, int Function(T) id) =>
      saved.map(id).toSet().difference(all.map(id).toSet());

  static List<T> _merge<T>(
    List<T> all,
    List<T> saved,
    Set<int> deleted,
    int Function(T) id,
  ) {
    final byId = {
      for (final x in all)
        if (!deleted.contains(id(x))) id(x): x,
      for (final x in saved) id(x): x,
    };
    return byId.values.toList();
  }

  /// Takes back an earlier change.
  Future<bool> undo(Changes changes) async => await _commit(changes) != null;

  /// Completes a task with its open sub-tasks, or reopens it together with
  /// its parents. So a done task never has open sub-tasks.
  Future<Changes?> toggle(Task task) {
    final affected = task.done
        ? [task, ..._ancestorsOf(task).where((t) => t.done)]
        : [task, ..._descendantsOf(task.id).where((t) => !t.done)];
    return _commit(
      Changes(
        saveTasks: [for (final t in affected) t.copyWith(done: !task.done)],
      ),
    );
  }

  /// Saves a changed task; reverts it and returns false if storage fails.
  Future<bool> save(Task changed) async =>
      await _commit(Changes(saveTasks: [changed])) != null;

  /// Deletes a task with its sub-tasks.
  Future<Changes?> delete(Task task) => _commit(
    Changes(
      deleteTasks: {task.id, for (final t in _descendantsOf(task.id)) t.id},
    ),
  );

  /// Moves [task] by [delta] places (-1 = up, 1 = down) within [among], the
  /// open tasks shown around it.
  Future<void> move(Task task, int delta, {List<Task>? among}) async {
    final open = [...among ?? openTasks];
    final from = open.indexWhere((t) => t.id == task.id);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= open.length) return;
    open.insert(to, open.removeAt(from));
    await _saveOrder(open);
  }

  /// Applies a drag in the open list. [newIndex] is the final position
  /// (as reported by `onReorderItem`).
  Future<void> reorderOpen(int oldIndex, int newIndex) async {
    final open = openTasks;
    if (newIndex == oldIndex) return;
    open.insert(newIndex, open.removeAt(oldIndex));
    await _saveOrder(open);
  }

  /// Puts [wanted] in this order and leaves every other task in its place.
  Future<void> _saveOrder(List<Task> wanted) async {
    final ids = {for (final t in wanted) t.id};
    final next = wanted.iterator;
    final ordered = [
      for (final t in _tasks)
        if (ids.contains(t.id)) (next..moveNext()).current else t,
    ];
    await _commit(
      Changes(
        saveTasks: [
          for (var i = 0; i < ordered.length; i++)
            if (ordered[i].sortOrder != i) ordered[i].copyWith(sortOrder: i),
        ],
      ),
    );
  }

  /// Deletes the completed tasks shown in All tasks, with their sub-tasks.
  /// Returns null when there were none or saving failed.
  Future<({int count, Changes undo})?> clearCompleted() async {
    final done = completedTasks;
    if (done.isEmpty) return null;
    final undo = await _commit(
      Changes(
        deleteTasks: {
          for (final t in done) ...[
            t.id,
            for (final sub in _descendantsOf(t.id)) sub.id,
          ],
        },
      ),
    );
    return undo == null ? null : (count: done.length, undo: undo);
  }

  /// Everything as a RodToDo JSON export.
  String exportJson() => TaskJson.encode(_snapshot, exportedAt: _clock());

  /// Replaces everything with [data].
  Future<bool> importData(Snapshot data) async {
    try {
      await _repo.replaceAll(data);
      _use(await _repo.fetchSnapshot());
      notifyListeners();
      return true;
    } on StorageException {
      _fail();
      return false;
    }
  }

  /// Parses [json] and replaces everything. Throws [FormatException] for
  /// files that are not RodToDo exports.
  Future<bool> importJson(String json) => importData(TaskJson.decode(json));

  void _fail() {
    _pendingError = TaskError.saveFailed;
    notifyListeners();
  }
}
