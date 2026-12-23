part of 'task_list_view_model.dart';

/// History, comments and templates.
extension ExtraActions on TaskListViewModel {
  // ---- history -----------------------------------------------------------

  /// Newest first.
  List<Completion> get history =>
      [..._completions]..sort((a, b) => b.at.compareTo(a.at));

  Progress progress(int goal) => Progress(_completions, today, goal);

  List<Completion> _completed(Iterable<Task> tasks) => [
    for (final t in tasks)
      Completion(id: _newId(), taskId: t.id, title: t.title, at: _clock()),
  ];

  /// The latest completion of each task, to take back when it is reopened.
  Set<int> _lastCompletions(Iterable<Task> tasks) => {
    for (final t in tasks)
      ?history.where((c) => c.taskId == t.id).firstOrNull?.id,
  };

  Future<Changes?> clearHistory() =>
      _commit(Changes(deleteCompletions: {for (final c in _completions) c.id}));

  // ---- home-screen widget ------------------------------------------------

  /// Open tasks for the widget: overdue, today and the next six days, so it
  /// stays right for a week without opening the app.
  List<Task> get widgetTasks {
    final end = DateTime(today.year, today.month, today.day + 7);
    return _visible
        .where((t) => !t.done && (t.day?.isBefore(end) ?? false))
        .toList()
      ..sort(TaskListViewModel._bySchedule);
  }

  // ---- comments ----------------------------------------------------------

  /// Oldest first.
  List<Comment> commentsOf(int taskId) =>
      _comments.where((c) => c.taskId == taskId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  Future<bool> addComment(
    Task task, {
    String text = '',
    String? file,
    String? fileName,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty && file == null) return false;
    final comment = Comment(
      id: _newId(),
      taskId: task.id,
      createdAt: _clock(),
      text: clean,
      file: file,
      fileName: fileName,
    );
    return await _commit(Changes(saveComments: [comment])) != null;
  }

  Future<Changes?> deleteComment(Comment comment) =>
      _commit(Changes(deleteComments: {comment.id}));

  /// Stored names of all attachments.
  Set<String> get attachedFiles => {for (final c in _comments) ?c.file};

  // ---- templates ---------------------------------------------------------

  List<ListTemplate> get templates => _templates;

  /// Keeps sections, open tasks and sub-tasks of a list, without dates.
  Future<ListTemplate?> saveAsTemplate(TaskList list, String name) async {
    final lines = <String>[];
    void put(Task t, int depth) {
      final title = t.title.replaceAll(RegExp(r'\s+'), ' ');
      lines.add('${'  ' * depth}- $title');
      for (final sub in subtasksOf(t.id).where((s) => !s.done)) {
        put(sub, depth + 1);
      }
    }

    for (final t in tasksIn(list.id, null)) {
      put(t, 0);
    }
    for (final s in sectionsOf(list.id)) {
      lines.add('# ${s.name.replaceAll(RegExp(r'\s+'), ' ')}');
      for (final t in tasksIn(list.id, s.id)) {
        put(t, 0);
      }
    }
    final template = ListTemplate(
      id: _newId(),
      name: name.trim(),
      content: lines.join('\n'),
    );
    if (template.name.isEmpty) return null;
    final undo = await _commit(Changes(saveTemplates: [template]));
    return undo == null ? null : template;
  }

  Future<Changes?> deleteTemplate(ListTemplate template) =>
      _commit(Changes(deleteTemplates: {template.id}));

  /// Creates a list from [template].
  Future<TaskList?> useTemplate(ListTemplate template) async {
    final list = TaskList(
      id: _newId(),
      name: template.name,
      sortOrder: _lists.fold(-1, (m, l) => max(m, l.sortOrder)) + 1,
    );
    final sections = <Section>[];
    final tasks = <Task>[];
    final parents = <Task>[];
    var order = _tasks.fold(-1, (m, t) => max(m, t.sortOrder));
    for (final line in template.content.split('\n')) {
      if (line.startsWith('# ') && line.substring(2).trim().isNotEmpty) {
        sections.add(
          Section(
            id: _newId(),
            listId: list.id,
            name: line.substring(2).trim(),
            sortOrder: sections.length,
          ),
        );
        parents.clear();
        continue;
      }
      final m = RegExp(r'^((?:  )*)- (.*\S)').firstMatch(line);
      if (m == null) continue;
      final depth = min(
        min(m[1]!.length ~/ 2, parents.length),
        Task.maxSubtaskLevels,
      );
      parents.removeRange(depth, parents.length);
      final task = Task(
        id: _newId(),
        title: m[2]!,
        createdAt: _clock(),
        sortOrder: ++order,
        listId: list.id,
        sectionId: sections.lastOrNull?.id,
        parentId: parents.lastOrNull?.id,
      );
      tasks.add(task);
      parents.add(task);
    }
    final undo = await _commit(
      Changes(saveLists: [list], saveSections: sections, saveTasks: tasks),
    );
    return undo == null ? null : list;
  }
}
