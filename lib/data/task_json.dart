import 'dart:convert';

import '../domain/organise.dart';
import '../domain/task.dart';

/// JSON format for export and import.
///
/// ```json
/// {"app": "RodToDo", "version": 2, "exportedAt": "...",
///  "lists": [...], "sections": [...], "labels": [...], "tasks": [...]}
/// ```
///
/// Version 1 files hold only tasks and still import; they land in the Inbox.
abstract final class TaskJson {
  static const version = 2;

  static String encode(Snapshot data, {required DateTime exportedAt}) {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'RodToDo',
      'version': version,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'lists': [
        for (final l in data.lists)
          {
            'id': l.id,
            'name': l.name,
            'color': l.color.name,
            'parentId': l.parentId,
            'favourite': l.favourite,
            'archived': l.archived,
            'sortOrder': l.sortOrder,
          },
      ],
      'sections': [
        for (final s in data.sections)
          {
            'id': s.id,
            'listId': s.listId,
            'name': s.name,
            'folded': s.folded,
            'sortOrder': s.sortOrder,
          },
      ],
      'labels': [
        for (final l in data.labels) {'id': l.id, 'name': l.name},
      ],
      'tasks': [for (final t in data.tasks) _taskToJson(t)],
    });
  }

  /// Throws [FormatException] when [source] is not a valid export.
  static Snapshot decode(String source) {
    final Object? parsed;
    try {
      parsed = jsonDecode(source);
    } on FormatException {
      throw const FormatException('Not a JSON file');
    }
    if (parsed is! Map || parsed['app'] != 'RodToDo') {
      throw const FormatException('Not a RodToDo export');
    }
    final Map<dynamic, dynamic> root = parsed;
    final v = root['version'];
    if (v is! int || v > version) {
      throw const FormatException('Unsupported export version');
    }
    if (root['tasks'] is! List) throw const FormatException('Missing tasks');
    List<T> read<T>(String key, T Function(Map<String, dynamic>) convert) => [
      for (final x in root[key] as List? ?? const [])
        convert(x as Map<String, dynamic>),
    ];
    try {
      return _repair(
        Snapshot(
          lists: read('lists', _listFromJson),
          sections: read(
            'sections',
            (j) => Section(
              id: j['id'] as int,
              listId: j['listId'] as int,
              name: _name(j['name']),
              folded: j['folded'] as bool? ?? false,
              sortOrder: j['sortOrder'] as int,
            ),
          ),
          labels: read(
            'labels',
            (j) => Label(id: j['id'] as int, name: _name(j['name'])),
          ),
          tasks: read('tasks', _taskFromJson),
        ),
      );
    } catch (_) {
      throw const FormatException('Broken entry');
    }
  }

  static String _name(Object? value) {
    final name = (value as String).trim();
    if (name.isEmpty) throw const FormatException('Empty name');
    return name;
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static TaskList _listFromJson(Map<String, dynamic> j) => TaskList(
    id: j['id'] as int,
    name: _name(j['name']),
    color: ListColor.values.asNameMap()[j['color']] ?? ListColor.blue,
    parentId: j['parentId'] as int?,
    favourite: j['favourite'] as bool? ?? false,
    archived: j['archived'] as bool? ?? false,
    sortOrder: j['sortOrder'] as int,
  );

  static Map<String, Object?> _taskToJson(Task t) => {
    'id': t.id,
    'title': t.title,
    'done': t.done,
    'createdAt': t.createdAt.toUtc().toIso8601String(),
    'sortOrder': t.sortOrder,
    'dueDate': t.dueDate == null ? null : _day(t.dueDate!),
    'note': t.note,
    'priority': t.priority.name,
    'listId': t.listId,
    'sectionId': t.sectionId,
    'parentId': t.parentId,
    'labelIds': t.labelIds.toList()..sort(),
  };

  static Task _taskFromJson(Map<String, dynamic> j) {
    final due = j['dueDate'] as String?;
    final dueParsed = due == null ? null : DateTime.parse(due);
    // Version 1 only knew "high" or not.
    final oldHigh = j['highPriority'] as bool? ?? false;
    return Task(
      id: j['id'] as int,
      title: _name(j['title']),
      done: j['done'] as bool? ?? false,
      createdAt: DateTime.parse(j['createdAt'] as String),
      sortOrder: j['sortOrder'] as int,
      dueDate: dueParsed == null
          ? null
          : DateTime(dueParsed.year, dueParsed.month, dueParsed.day),
      note: j['note'] as String?,
      priority:
          Priority.values.asNameMap()[j['priority']] ??
          (oldHigh ? Priority.high : Priority.none),
      listId: j['listId'] as int?,
      sectionId: j['sectionId'] as int?,
      parentId: j['parentId'] as int?,
      labelIds: {...(j['labelIds'] as List? ?? const []).cast<int>()},
    );
  }

  /// Cuts links that point to nothing or run in circles, so a damaged file
  /// never hides a task: it moves to the Inbox or to the top level instead.
  static Snapshot _repair(Snapshot data) {
    final listParents = _safeParents({
      for (final l in data.lists) l.id: l.parentId,
    });
    final lists = [
      for (final l in data.lists) l.copyWith(parentId: () => listParents[l.id]),
    ];
    final sections = [
      for (final s in data.sections)
        if (listParents.containsKey(s.listId)) s,
    ];
    final sectionList = {for (final s in sections) s.id: s.listId};
    final labelIds = {for (final l in data.labels) l.id};
    final taskParents = _safeParents({
      for (final t in data.tasks) t.id: t.parentId,
    });
    final tasks = [
      for (final t in data.tasks)
        t.copyWith(
          listId: () => listParents.containsKey(t.listId) ? t.listId : null,
          sectionId: () =>
              t.sectionId != null &&
                  t.listId != null &&
                  sectionList[t.sectionId] == t.listId
              ? t.sectionId
              : null,
          parentId: () => taskParents[t.id],
          labelIds: t.labelIds.intersection(labelIds),
        ),
    ];
    return Snapshot(
      lists: lists,
      sections: sections,
      labels: data.labels,
      tasks: tasks,
    );
  }

  static Map<int, int?> _safeParents(Map<int, int?> parents) {
    final safe = {
      for (final e in parents.entries)
        e.key: parents.containsKey(e.value) ? e.value : null,
    };
    for (final id in safe.keys.toList()) {
      final seen = {id};
      var parent = safe[id];
      while (parent != null) {
        if (!seen.add(parent)) {
          safe[id] = null;
          break;
        }
        parent = safe[parent];
      }
    }
    return safe;
  }
}
