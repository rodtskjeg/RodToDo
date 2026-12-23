part of 'task_list_view_model.dart';

/// Search, saved filters, the calendar, and changes to several tasks at
/// once. Undo works as in [OrganiseActions].
extension FindActions on TaskListViewModel {
  // ---- finding -----------------------------------------------------------

  /// Matching tasks outside the archive, sub-tasks included.
  List<Task> search(TaskQuery query) =>
      _visible.where((t) => query.matches(t, today)).toList();

  /// [tasks] as headings and rows, the way [options] asks for.
  List<TaskGroup> arranged(List<Task> tasks, ViewOptions options) => arrange(
    tasks,
    options,
    today: today,
    labelText: (t) => labelNames(t.labelIds).join(', '),
  );

  List<SavedFilter> get filters => _filters;

  SavedFilter? filterById(int id) =>
      _filters.where((f) => f.id == id).firstOrNull;

  Future<SavedFilter?> createFilter(String name, TaskQuery query) async {
    final clean = name.trim();
    if (clean.isEmpty) return null;
    final filter = SavedFilter(
      id: _newId(),
      name: clean,
      query: query,
      sortOrder: _filters.fold(-1, (m, f) => max(m, f.sortOrder)) + 1,
    );
    final undo = await _commit(Changes(saveFilters: [filter]));
    return undo == null ? null : filter;
  }

  Future<bool> saveFilter(SavedFilter filter) async =>
      await _commit(Changes(saveFilters: [filter])) != null;

  Future<Changes?> deleteFilter(SavedFilter filter) =>
      _commit(Changes(deleteFilters: {filter.id}));

  /// Tasks by day, for the calendar: in time order, completed ones last.
  Map<DateTime, List<Task>> get tasksByDay {
    final days = <DateTime, List<Task>>{};
    final dated = _visible.where((t) => t.day != null).toList()
      ..sort(
        (a, b) => a.done == b.done
            ? TaskListViewModel._bySchedule(a, b)
            : (a.done ? 1 : -1),
      );
    for (final t in dated) {
      days.putIfAbsent(t.day!, () => []).add(t);
    }
    return days;
  }

  // ---- several tasks -----------------------------------------------------

  Future<Changes?> saveAll(Iterable<Task> changed) =>
      _commit(Changes(saveTasks: [for (final t in changed) t.tidied]));

  /// Completes open tasks with their sub-tasks. Repeating ones move on.
  Future<Changes?> completeAll(Iterable<Task> tasks) {
    final changed = <int, Task>{};
    void put(Iterable<Task> more) {
      for (final t in more) {
        changed[t.id] = t;
      }
    }

    final open = tasks.where((t) => !t.done).toList();
    bool repeats(Task t) => t.repeat != null && t.dueDate != null;
    open.where(repeats).forEach((t) => put(_nextRound(t)));
    for (final t in open.where((t) => !repeats(t))) {
      put([
        for (final x in [t, ..._descendantsOf(t.id)]) x.copyWith(done: true),
      ]);
    }
    return _commit(
      Changes(
        saveTasks: changed.values.toList(),
        saveCompletions: _completed([
          ...open.where(repeats),
          for (final t in changed.values)
            if (t.done && !(taskById(t.id)?.done ?? true)) t,
        ]),
      ),
    );
  }

  /// Moves tasks to a list. Sub-tasks stay with a parent that also moves.
  Future<Changes?> moveAll(Iterable<Task> tasks, int? listId) {
    final ids = {for (final t in tasks) t.id};
    return _commit(
      Changes(
        saveTasks: [
          for (final t in tasks)
            if (t.listId != listId &&
                !_ancestorsOf(t).any((p) => ids.contains(p.id)))
              ..._moved(t, listId, null),
        ],
      ),
    );
  }

  Future<Changes?> deleteAll(Iterable<Task> tasks) => _commit(
    Changes(
      deleteTasks: {
        for (final t in tasks) ...{
          t.id,
          for (final sub in _descendantsOf(t.id)) sub.id,
        },
      },
    ),
  );
}
