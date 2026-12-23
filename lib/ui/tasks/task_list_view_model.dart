import 'package:flutter/foundation.dart';

import '../../data/repositories/task_repository.dart';
import '../../data/task_json.dart';
import '../../domain/task.dart';

/// Errors the UI shows once, for example in a snackbar.
enum TaskError { saveFailed }

/// The three lists the user can switch between.
enum TaskView { today, upcoming, all }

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
  bool _isLoading = true;
  Object? _loadError;
  TaskError? _pendingError;

  List<Task> get tasks => _tasks;
  List<Task> get openTasks => _tasks.where((t) => !t.done).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.done).toList();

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
    final list = _tasks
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
  List<Task> get todayDone => _tasks
      .where((x) => x.done && x.dueDate != null && _day(x.dueDate!) == today)
      .toList();

  /// Open tasks due after today, grouped by day.
  List<DayGroup> get upcoming {
    final t = today;
    final future =
        _tasks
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

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      _tasks = await _repo.fetchAll();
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
          highPriority: draft.highPriority,
        ),
      );
      _tasks = [..._tasks, created];
      notifyListeners();
      return true;
    } on StorageException {
      _fail();
      return false;
    }
  }

  /// Returns false when saving failed (the change is then reverted).
  Future<bool> toggle(Task task) => save(task.copyWith(done: !task.done));

  /// Saves a changed task; reverts it and returns false if storage fails.
  Future<bool> save(Task changed) async {
    final before = _tasks;
    _tasks = [
      for (final t in _tasks)
        if (t.id == changed.id) changed else t,
    ];
    notifyListeners();
    try {
      await _repo.update(changed);
      return true;
    } on StorageException {
      _tasks = before;
      _fail();
      return false;
    }
  }

  Future<void> delete(Task task) async {
    final before = _tasks;
    _tasks = _tasks.where((t) => t.id != task.id).toList();
    notifyListeners();
    try {
      await _repo.delete(task.id);
    } on StorageException {
      _tasks = before;
      _fail();
    }
  }

  Future<void> undoDelete(Task task) async {
    try {
      await _repo.restore(task);
      _tasks = [..._tasks, task]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      notifyListeners();
    } on StorageException {
      _fail();
    }
  }

  /// Moves an open task [delta] places (-1 = up, 1 = down) in the manual
  /// order.
  Future<void> move(Task task, int delta) async {
    final open = openTasks;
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

  Future<void> _saveOrder(List<Task> open) async {
    final ordered = [...open, ...completedTasks];
    final before = _tasks;
    _tasks = [
      for (var i = 0; i < ordered.length; i++)
        ordered[i].copyWith(sortOrder: i),
    ];
    notifyListeners();
    try {
      await _repo.reorder([for (final t in ordered) t.id]);
    } on StorageException {
      _tasks = before;
      _fail();
    }
  }

  /// Deletes all done tasks and returns them for Undo.
  Future<List<Task>> clearCompleted() async {
    try {
      final removed = await _repo.deleteCompleted();
      _tasks = openTasks;
      notifyListeners();
      return removed;
    } on StorageException {
      _fail();
      return const [];
    }
  }

  Future<void> undoClear(List<Task> removed) async {
    try {
      for (final t in removed) {
        await _repo.restore(t);
      }
      await load();
    } on StorageException {
      _fail();
    }
  }

  /// All tasks as a RodToDo JSON export.
  String exportJson() => TaskJson.encode(_tasks, exportedAt: _clock());

  /// Replaces every task with [tasks].
  Future<bool> importTasks(List<Task> tasks) async {
    try {
      await _repo.replaceAll(tasks);
      _tasks = await _repo.fetchAll();
      notifyListeners();
      return true;
    } on StorageException {
      _fail();
      return false;
    }
  }

  /// Parses [json] and replaces every task. Throws [FormatException] for
  /// files that are not RodToDo exports.
  Future<bool> importJson(String json) => importTasks(TaskJson.decode(json));

  void _fail() {
    _pendingError = TaskError.saveFailed;
    notifyListeners();
  }
}
