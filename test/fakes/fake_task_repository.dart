import 'package:to_do_app/data/repositories/task_repository.dart';
import 'package:to_do_app/domain/task.dart';

/// In-memory [TaskRepository] for tests. Set [failNext] to make the next
/// call throw a [StorageException].
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository([List<Task> initial = const []])
    : _tasks = [...initial],
      _nextId = initial.fold(0, (m, t) => t.id > m ? t.id : m) + 1;

  final List<Task> _tasks;
  int _nextId;
  bool failNext = false;
  DateTime now = DateTime(2026, 12, 22, 9);

  void _maybeFail() {
    if (failNext) {
      failNext = false;
      throw StorageException('fake failure');
    }
  }

  List<Task> get tasks => List.unmodifiable(_tasks);

  @override
  Future<List<Task>> fetchAll() async {
    _maybeFail();
    return [..._tasks]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<Task> add(TaskDraft draft) async {
    _maybeFail();
    final order = _tasks.fold(-1, (m, t) => t.sortOrder > m ? t.sortOrder : m);
    final t = Task(
      id: _nextId++,
      title: draft.title,
      createdAt: now,
      sortOrder: order + 1,
      dueDate: draft.dueDate,
      note: draft.note,
      highPriority: draft.highPriority,
    );
    _tasks.add(t);
    return t;
  }

  @override
  Future<void> update(Task task) async {
    _maybeFail();
    final i = _tasks.indexWhere((t) => t.id == task.id);
    _tasks[i] = task;
  }

  @override
  Future<void> delete(int id) async {
    _maybeFail();
    _tasks.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> restore(Task task) async {
    _maybeFail();
    _tasks
      ..removeWhere((t) => t.id == task.id)
      ..add(task);
  }

  @override
  Future<void> reorder(List<int> ids) async {
    _maybeFail();
    for (var i = 0; i < ids.length; i++) {
      final j = _tasks.indexWhere((t) => t.id == ids[i]);
      _tasks[j] = _tasks[j].copyWith(sortOrder: i);
    }
  }

  @override
  Future<List<Task>> deleteCompleted() async {
    _maybeFail();
    final done = _tasks.where((t) => t.done).toList();
    _tasks.removeWhere((t) => t.done);
    return done;
  }

  @override
  Future<void> replaceAll(List<Task> tasks) async {
    _maybeFail();
    _tasks
      ..clear()
      ..addAll(tasks);
  }
}
