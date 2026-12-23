import '../../domain/task.dart';

/// Thrown when the task storage cannot be read or written.
class StorageException implements Exception {
  StorageException(this.cause);
  final Object cause;

  @override
  String toString() => 'StorageException: $cause';
}

/// Source of truth for tasks. Every method throws [StorageException] on
/// failure.
abstract interface class TaskRepository {
  /// All tasks, ordered by [Task.sortOrder].
  Future<List<Task>> fetchAll();

  /// Stores a new task at the end of the list.
  Future<Task> add(TaskDraft draft);

  Future<void> update(Task task);

  Future<void> delete(int id);

  /// Puts back a deleted task with its old id and position (used by Undo).
  Future<void> restore(Task task);

  /// Saves a new order; [ids] lists every task id in the wanted order.
  Future<void> reorder(List<int> ids);

  /// Deletes all done tasks and returns them, so they can be restored.
  Future<List<Task>> deleteCompleted();

  /// Replaces all tasks with [tasks] (JSON import).
  Future<void> replaceAll(List<Task> tasks);
}
