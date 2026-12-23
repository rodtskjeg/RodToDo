part of 'task_list_view_model.dart';

/// A list with its level in the tree (0 = top).
typedef ListNode = ({TaskList list, int depth});

/// Lists, sections, labels and sub-tasks. Actions that can be undone return
/// the [Changes] to pass to [TaskListViewModel.undo], or null on failure.
extension OrganiseActions on TaskListViewModel {
  int _newId() => ++_maxId;

  // ---- trees -------------------------------------------------------------

  List<Task> _descendantsOf(int taskId) => [
    for (final t in _tasks)
      if (t.parentId == taskId) ...[t, ..._descendantsOf(t.id)],
  ];

  List<Task> _ancestorsOf(Task task) {
    final parent = _tasks.where((t) => t.id == task.parentId).firstOrNull;
    return parent == null ? const [] : [parent, ..._ancestorsOf(parent)];
  }

  List<TaskList> _sublistsOf(int listId) => [
    for (final l in _lists)
      if (l.parentId == listId) ...[l, ..._sublistsOf(l.id)],
  ];

  Set<int> _withSublists(int listId) => {
    listId,
    for (final l in _sublistsOf(listId)) l.id,
  };

  Set<int> get _archivedListIds => {
    for (final l in _lists)
      if (l.archived) ..._withSublists(l.id),
  };

  /// Level of a list: 0 at the top, -1 for "no list".
  int _listDepth(int? listId) {
    final l = listById(listId);
    return l == null ? -1 : _listDepth(l.parentId) + 1;
  }

  /// Levels of sub-lists below a list.
  int _listHeight(int listId) => _lists
      .where((l) => l.parentId == listId)
      .fold(0, (h, l) => max(h, _listHeight(l.id) + 1));

  // ---- lists -------------------------------------------------------------

  List<TaskList> get allLists => _lists;

  TaskList? listById(int? id) => _lists.where((l) => l.id == id).firstOrNull;

  /// Lists outside the archive in display order: favourites first on every
  /// level, sub-lists below their parent.
  List<ListNode> get listTree {
    List<ListNode> level(int? parentId, int depth) {
      final here = _lists.where((l) => l.parentId == parentId && !l.archived);
      return [
        for (final l in [
          ...here.where((l) => l.favourite),
          ...here.where((l) => !l.favourite),
        ]) ...[(list: l, depth: depth), ...level(l.id, depth + 1)],
      ];
    }

    return level(null, 0);
  }

  /// Lists the user archived; their sub-lists come back with them.
  List<TaskList> get archivedLists => _lists.where((l) => l.archived).toList();

  bool canHoldSublists(TaskList list) =>
      _listDepth(list.id) < TaskList.maxLevels - 1;

  bool _fits(TaskList list, int? parentId) =>
      parentId == null ||
      (listById(parentId) != null &&
          !_withSublists(list.id).contains(parentId) &&
          _listDepth(parentId) + 1 + _listHeight(list.id) < TaskList.maxLevels);

  /// Lists that [list] can be put into.
  List<TaskList> possibleParents(TaskList? list) => [
    for (final n in listTree)
      if (list == null ? canHoldSublists(n.list) : _fits(list, n.list.id))
        n.list,
  ];

  /// Returns null when the name is empty, the parent is too deep, or saving
  /// failed.
  Future<TaskList?> createList({
    required String name,
    ListColor color = ListColor.blue,
    int? parentId,
    bool favourite = false,
  }) async {
    final clean = name.trim();
    final parent = listById(parentId);
    if (clean.isEmpty) return null;
    if (parentId != null && (parent == null || !canHoldSublists(parent))) {
      return null;
    }
    try {
      final created = await _repo.addList(
        name: clean,
        color: color,
        parentId: parentId,
        favourite: favourite,
      );
      _lists = [..._lists, created];
      _seen([created.id]);
      _changed();
      return created;
    } on StorageException {
      _fail();
      return null;
    }
  }

  Future<bool> saveList(TaskList list) async {
    final name = list.name.trim();
    if (name.isEmpty || !_fits(list, list.parentId)) return false;
    return await _commit(Changes(saveLists: [list.copyWith(name: name)])) !=
        null;
  }

  Future<Changes?> archiveList(TaskList list) =>
      _commit(Changes(saveLists: [list.copyWith(archived: true)]));

  /// Brings a list back. If its parent is still archived it moves to the top,
  /// so it is always visible afterwards.
  Future<Changes?> restoreList(TaskList list) {
    final hidden = _archivedListIds.contains(list.parentId);
    return _commit(
      Changes(
        saveLists: [
          list.copyWith(
            archived: false,
            parentId: () => hidden ? null : list.parentId,
          ),
        ],
      ),
    );
  }

  /// What deleting [list] would remove, including its sub-lists.
  ({int sections, int tasks}) contentsOf(TaskList list) {
    final ids = _withSublists(list.id);
    return (
      sections: _sections.where((s) => ids.contains(s.listId)).length,
      tasks: _tasks.where((t) => ids.contains(t.listId)).length,
    );
  }

  /// Deletes a list with its sub-lists, sections and tasks.
  Future<Changes?> deleteList(TaskList list) {
    final ids = _withSublists(list.id);
    return _commit(
      Changes(
        deleteLists: ids,
        deleteSections: {
          for (final s in _sections)
            if (ids.contains(s.listId)) s.id,
        },
        deleteTasks: {
          for (final t in _tasks)
            if (ids.contains(t.listId)) t.id,
        },
      ),
    );
  }

  /// Copies a list with its sections and open tasks, without sub-lists.
  Future<TaskList?> duplicateList(TaskList list, String name) async {
    final copy = list.copyWith(
      id: _newId(),
      name: name,
      favourite: false,
      archived: false,
      sortOrder: _lists.fold(0, (m, l) => max(m, l.sortOrder)) + 1,
    );
    final sectionIds = <int, int>{};
    final sections = <Section>[];
    for (final s in sectionsOf(list.id)) {
      final id = sectionIds[s.id] = _newId();
      sections.add(s.copyWith(id: id, listId: copy.id));
    }
    final tasks = <Task>[];
    for (final t in _tasks) {
      if (t.listId != list.id || t.parentId != null || t.done) continue;
      _copyInto(
        tasks,
        t,
        (x) => x.copyWith(
          listId: () => copy.id,
          sectionId: () => sectionIds[x.sectionId],
        ),
      );
    }
    final undo = await _commit(
      Changes(saveLists: [copy], saveSections: sections, saveTasks: tasks),
    );
    return undo == null ? null : copy;
  }

  Task? taskById(int id) => _tasks.where((t) => t.id == id).firstOrNull;

  Section? sectionById(int? id) =>
      _sections.where((s) => s.id == id).firstOrNull;

  // ---- tasks in lists ----------------------------------------------------

  /// Open tasks of a list (null = Inbox) in one section (null = none),
  /// without sub-tasks.
  List<Task> tasksIn(int? listId, int? sectionId) => _tasks
      .where(
        (t) =>
            !t.done &&
            t.parentId == null &&
            t.listId == listId &&
            t.sectionId == sectionId,
      )
      .toList();

  List<Task> completedIn(int? listId) => _tasks
      .where((t) => t.done && t.parentId == null && t.listId == listId)
      .toList();

  /// Number of open tasks in a list (null = Inbox), without sub-tasks.
  int openCount(int? listId) => _tasks
      .where((t) => !t.done && t.parentId == null && t.listId == listId)
      .length;

  /// Copies [task] and its open sub-tasks to the end of [out]; [change]
  /// adjusts every copy.
  Task _copyInto(List<Task> out, Task task, Task Function(Task) change) {
    final last = _tasks.fold(0, (m, t) => max(m, t.sortOrder));
    final copy = change(
      task,
    ).copyWith(id: _newId(), done: false, sortOrder: last + out.length + 1);
    out.add(copy);
    for (final sub in subtasksOf(task.id).where((t) => !t.done)) {
      _copyInto(out, sub, (x) => change(x).copyWith(parentId: () => copy.id));
    }
    return copy;
  }

  Future<Task?> duplicateTask(Task task) async {
    final copies = <Task>[];
    final copy = _copyInto(copies, task, (t) => t);
    final undo = await _commit(Changes(saveTasks: copies));
    return undo == null ? null : copy;
  }

  /// Moves a task with its sub-tasks. A sub-task that leaves its place
  /// becomes a task of its own.
  Future<Changes?> moveTask(Task task, {int? listId, int? sectionId}) =>
      _commit(Changes(saveTasks: _moved(task, listId, sectionId)));

  List<Task> _moved(Task task, int? listId, int? sectionId) {
    final stays = task.listId == listId && task.sectionId == sectionId;
    Task moved(Task t) =>
        t.copyWith(listId: () => listId, sectionId: () => sectionId);
    return [
      moved(task).copyWith(parentId: () => stays ? task.parentId : null),
      for (final t in _descendantsOf(task.id)) moved(t),
    ];
  }

  // ---- sub-tasks ---------------------------------------------------------

  /// Direct sub-tasks in manual order, open and done.
  List<Task> subtasksOf(int taskId) =>
      _tasks.where((t) => t.parentId == taskId).toList();

  (int, int) subtaskProgress(Task task) {
    final subs = subtasksOf(task.id);
    return (subs.where((t) => t.done).length, subs.length);
  }

  bool canAddSubtask(Task task) =>
      _ancestorsOf(task).length < Task.maxSubtaskLevels;

  /// Adds a sub-task and reopens its parents. Returns null when the title is
  /// empty, the parent is too deep, or saving failed.
  Future<Task?> addSubtask(Task parent, String title) async {
    final clean = title.trim();
    if (clean.isEmpty || !canAddSubtask(parent)) return null;
    final sub = Task(
      id: _newId(),
      title: clean,
      createdAt: _clock(),
      sortOrder: _tasks.fold(0, (m, t) => max(m, t.sortOrder)) + 1,
      listId: parent.listId,
      sectionId: parent.sectionId,
      parentId: parent.id,
    );
    final undo = await _commit(
      Changes(
        saveTasks: [
          for (final t in [parent, ..._ancestorsOf(parent)])
            if (t.done) t.copyWith(done: false),
          sub,
        ],
      ),
    );
    return undo == null ? null : sub;
  }

  // ---- sections ----------------------------------------------------------

  List<Section> sectionsOf(int? listId) =>
      _sections.where((s) => s.listId == listId).toList();

  Future<Section?> addSection(int listId, String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return null;
    try {
      final created = await _repo.addSection(listId: listId, name: clean);
      _sections = [..._sections, created];
      _seen([created.id]);
      _changed();
      return created;
    } on StorageException {
      _fail();
      return null;
    }
  }

  Future<bool> saveSection(Section section) async {
    final name = section.name.trim();
    if (name.isEmpty) return false;
    return await _commit(
          Changes(saveSections: [section.copyWith(name: name)]),
        ) !=
        null;
  }

  /// Moves a section by [delta] places within its list.
  Future<void> moveSection(Section section, int delta) async {
    final all = sectionsOf(section.listId);
    final from = all.indexWhere((s) => s.id == section.id);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= all.length) return;
    all.insert(to, all.removeAt(from));
    await _commit(
      Changes(
        saveSections: [
          for (var i = 0; i < all.length; i++) all[i].copyWith(sortOrder: i),
        ],
      ),
    );
  }

  /// Deletes a section with its tasks.
  Future<Changes?> deleteSection(Section section) => _commit(
    Changes(
      deleteSections: {section.id},
      deleteTasks: {
        for (final t in _tasks)
          if (t.sectionId == section.id) t.id,
      },
    ),
  );

  // ---- labels ------------------------------------------------------------

  /// All labels from A to Z.
  List<Label> get labels =>
      [..._labels]..sort((a, b) => _fold(a.name).compareTo(_fold(b.name)));

  static String _fold(String name) => name.trim().toLowerCase();

  Label? _labelNamed(String name) =>
      _labels.where((l) => _fold(l.name) == _fold(name)).firstOrNull;

  bool labelNameTaken(String name, {Label? except}) {
    final found = _labelNamed(name);
    return found != null && found.id != except?.id;
  }

  /// Names of the given labels from A to Z.
  List<String> labelNames(Set<int> ids) => [
    for (final l in labels)
      if (ids.contains(l.id)) l.name,
  ];

  /// Open tasks with a label, outside the archive.
  List<Task> tasksWithLabel(int labelId) =>
      _visible.where((t) => !t.done && t.labelIds.contains(labelId)).toList();

  /// Creates a label, or returns the existing one with that name.
  Future<Label?> createLabel(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return null;
    final existing = _labelNamed(clean);
    if (existing != null) return existing;
    try {
      final created = await _repo.addLabel(clean);
      _labels = [..._labels, created];
      _seen([created.id]);
      _changed();
      return created;
    } on StorageException {
      _fail();
      return null;
    }
  }

  /// Returns false when the name is empty or taken, or saving failed.
  Future<bool> renameLabel(Label label, String name) async {
    final clean = name.trim();
    if (clean.isEmpty || labelNameTaken(clean, except: label)) return false;
    return await _commit(
          Changes(
            saveLabels: [Label(id: label.id, name: clean)],
          ),
        ) !=
        null;
  }

  /// Deletes a label; tasks that had it stay.
  Future<Changes?> deleteLabel(Label label) => _commit(
    Changes(
      deleteLabels: {label.id},
      saveTasks: [
        for (final t in _tasks)
          if (t.labelIds.contains(label.id))
            t.copyWith(labelIds: t.labelIds.difference({label.id})),
      ],
    ),
  );
}
