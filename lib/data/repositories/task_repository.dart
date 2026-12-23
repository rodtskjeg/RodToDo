import '../../domain/organise.dart';
import '../../domain/task.dart';
import '../../domain/task_query.dart';

/// Thrown when the task storage cannot be read or written.
class StorageException implements Exception {
  StorageException(this.cause);
  final Object cause;

  @override
  String toString() => 'StorageException: $cause';
}

/// A set of saves and deletes that belong together. [TaskRepository.apply]
/// runs it completely or not at all.
class Changes {
  const Changes({
    this.saveLists = const [],
    this.saveSections = const [],
    this.saveLabels = const [],
    this.saveTasks = const [],
    this.deleteLists = const {},
    this.deleteSections = const {},
    this.deleteLabels = const {},
    this.deleteTasks = const {},
    this.saveFilters = const [],
    this.deleteFilters = const {},
  });

  final List<TaskList> saveLists;
  final List<Section> saveSections;
  final List<Label> saveLabels;
  final List<Task> saveTasks;
  final Set<int> deleteLists, deleteSections, deleteLabels, deleteTasks;
  final List<SavedFilter> saveFilters;
  final Set<int> deleteFilters;
}

/// Source of truth for tasks. Every method throws [StorageException] on
/// failure.
abstract interface class TaskRepository {
  /// All tasks, ordered by [Task.sortOrder].
  Future<List<Task>> fetchAll();

  /// Everything stored, each part in its manual order.
  Future<Snapshot> fetchSnapshot();

  /// Stores a new list after all others.
  Future<TaskList> addList({
    required String name,
    required ListColor color,
    int? parentId,
    bool favourite = false,
  });

  /// Stores a new section after all others.
  Future<Section> addSection({required int listId, required String name});

  Future<Label> addLabel(String name);

  /// Runs all [changes] in one transaction. Saving an unknown id inserts it.
  Future<void> apply(Changes changes);

  /// Stores a new task at the end of the list.
  Future<Task> add(TaskDraft draft);

  Future<void> update(Task task);

  Future<void> delete(int id);

  /// Puts back a deleted task with its old id and position (used by Undo).
  Future<void> restore(Task task);

  /// Replaces everything with [data] (JSON import).
  Future<void> replaceAll(Snapshot data);
}
