import 'package:flutter/foundation.dart';

import '../../data/repositories/task_repository.dart';
import '../../domain/task.dart';

/// Errors the UI shows once, for example in a snackbar.
enum TaskError { saveFailed }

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

  void _fail() {
    _pendingError = TaskError.saveFailed;
    notifyListeners();
  }
}
