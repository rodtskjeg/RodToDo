import 'package:to_do_app/data/repositories/task_repository.dart';
import 'package:to_do_app/domain/extras.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/task.dart';
import 'package:to_do_app/domain/task_query.dart';

/// In-memory [TaskRepository] for tests. Set [failNext] to make the next
/// call throw a [StorageException].
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository([
    List<Task> initial = const [],
    List<TaskList> lists = const [],
    List<Section> sections = const [],
    List<Label> labels = const [],
  ]) : _tasks = [...initial],
       _lists = [...lists],
       _sections = [...sections],
       _labels = [...labels];

  final List<Task> _tasks;
  final List<TaskList> _lists;
  final List<Section> _sections;
  final List<Label> _labels;
  final filters = <SavedFilter>[];
  final completions = <Completion>[];
  final comments = <Comment>[];
  final templates = <ListTemplate>[];

  static int _next(Iterable<int> ids) =>
      ids.fold(0, (m, id) => id > m ? id : m) + 1;
  bool failNext = false;
  DateTime now = DateTime(2026, 12, 22, 9);

  void _maybeFail() {
    if (failNext) {
      failNext = false;
      throw StorageException('fake failure');
    }
  }

  List<Task> get tasks => List.unmodifiable(_tasks);

  List<TaskList> get lists => List.unmodifiable(_lists);
  List<Section> get sections => List.unmodifiable(_sections);
  List<Label> get labels => List.unmodifiable(_labels);

  @override
  Future<Snapshot> fetchSnapshot() async {
    final tasks = await fetchAll();
    return Snapshot(
      lists: [..._lists]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      sections: [..._sections]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      labels: [..._labels],
      tasks: tasks,
      filters: [...filters],
      completions: [...completions],
      comments: [...comments],
      templates: [...templates],
    );
  }

  @override
  Future<TaskList> addList({
    required String name,
    required ListColor color,
    int? parentId,
    bool favourite = false,
  }) async {
    _maybeFail();
    final l = TaskList(
      id: _next(_lists.map((x) => x.id)),
      name: name,
      color: color,
      parentId: parentId,
      favourite: favourite,
      sortOrder: _next(_lists.map((x) => x.sortOrder)),
    );
    _lists.add(l);
    return l;
  }

  @override
  Future<Section> addSection({
    required int listId,
    required String name,
  }) async {
    _maybeFail();
    final s = Section(
      id: _next(_sections.map((x) => x.id)),
      listId: listId,
      name: name,
      sortOrder: _next(_sections.map((x) => x.sortOrder)),
    );
    _sections.add(s);
    return s;
  }

  @override
  Future<Label> addLabel(String name) async {
    _maybeFail();
    final l = Label(id: _next(_labels.map((x) => x.id)), name: name);
    _labels.add(l);
    return l;
  }

  static void _save<T>(List<T> all, List<T> changed, int Function(T) id) {
    for (final c in changed) {
      final i = all.indexWhere((x) => id(x) == id(c));
      i < 0 ? all.add(c) : all[i] = c;
    }
  }

  @override
  Future<void> apply(Changes changes) async {
    _maybeFail();
    _lists.removeWhere((x) => changes.deleteLists.contains(x.id));
    _sections.removeWhere((x) => changes.deleteSections.contains(x.id));
    _labels.removeWhere((x) => changes.deleteLabels.contains(x.id));
    _tasks.removeWhere((x) => changes.deleteTasks.contains(x.id));
    filters.removeWhere((x) => changes.deleteFilters.contains(x.id));
    _save(filters, changes.saveFilters, (x) => x.id);
    completions.removeWhere((x) => changes.deleteCompletions.contains(x.id));
    _save(completions, changes.saveCompletions, (x) => x.id);
    comments.removeWhere((x) => changes.deleteComments.contains(x.id));
    _save(comments, changes.saveComments, (x) => x.id);
    templates.removeWhere((x) => changes.deleteTemplates.contains(x.id));
    _save(templates, changes.saveTemplates, (x) => x.id);
    _save(_lists, changes.saveLists, (x) => x.id);
    _save(_sections, changes.saveSections, (x) => x.id);
    _save(_labels, changes.saveLabels, (x) => x.id);
    _save(_tasks, changes.saveTasks, (x) => x.id);
  }

  @override
  Future<List<Task>> fetchAll() async {
    _maybeFail();
    return [..._tasks]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<Task> add(TaskDraft draft) async {
    _maybeFail();
    final order = _tasks.fold(-1, (m, t) => t.sortOrder > m ? t.sortOrder : m);
    final t = draft.toTask(
      id: _next(_tasks.map((t) => t.id)),
      createdAt: now,
      sortOrder: order + 1,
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
  Future<void> replaceAll(Snapshot data) async {
    _maybeFail();
    filters
      ..clear()
      ..addAll(data.filters);
    completions
      ..clear()
      ..addAll(data.completions);
    comments
      ..clear()
      ..addAll(data.comments);
    templates
      ..clear()
      ..addAll(data.templates);
    _lists
      ..clear()
      ..addAll(data.lists);
    _sections
      ..clear()
      ..addAll(data.sections);
    _labels
      ..clear()
      ..addAll(data.labels);
    _tasks
      ..clear()
      ..addAll(data.tasks);
  }
}
