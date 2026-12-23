import 'dart:convert';

import '../domain/extras.dart';
import '../domain/organise.dart';
import '../domain/repeat.dart';
import '../domain/task.dart';
import '../domain/task_query.dart';

/// JSON format for export and import.
///
/// ```json
/// {"app": "RodToDo", "version": 5, "exportedAt": "...",
///  "lists": [...], "sections": [...], "labels": [...], "filters": [...],
///  "completions": [...], "comments": [...], "templates": [...],
///  "tasks": [...]}
/// ```
///
/// Older files still import. Version 1 holds only tasks, which land in the
/// Inbox; version 2 has no times, repeats, deadlines or reminders;
/// version 3 has no saved filters; version 4 has
/// no history, comments or templates. Attached files are not in the export,
/// only their names.
abstract final class TaskJson {
  static const version = 5;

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
      'filters': [
        for (final f in data.filters)
          {
            'id': f.id,
            'name': f.name,
            'query': f.query.toJson(),
            'sortOrder': f.sortOrder,
          },
      ],
      'completions': [
        for (final c in data.completions)
          {
            'id': c.id,
            'taskId': c.taskId,
            'title': c.title,
            'at': c.at.toUtc().toIso8601String(),
          },
      ],
      'comments': [
        for (final c in data.comments)
          {
            'id': c.id,
            'taskId': c.taskId,
            'createdAt': c.createdAt.toUtc().toIso8601String(),
            'text': c.text,
            'file': c.file,
            'fileName': c.fileName,
          },
      ],
      'templates': [
        for (final t in data.templates)
          {'id': t.id, 'name': t.name, 'content': t.content},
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
          filters: read(
            'filters',
            (j) => SavedFilter(
              id: j['id'] as int,
              name: _name(j['name']),
              query: TaskQuery.fromJson(j['query']),
              sortOrder: j['sortOrder'] as int,
            ),
          ),
          completions: read(
            'completions',
            (j) => Completion(
              id: j['id'] as int,
              taskId: j['taskId'] as int,
              title: _name(j['title']),
              at: DateTime.parse(j['at'] as String),
            ),
          ),
          comments: read(
            'comments',
            (j) => Comment(
              id: j['id'] as int,
              taskId: j['taskId'] as int,
              createdAt: DateTime.parse(j['createdAt'] as String),
              text: j['text'] as String? ?? '',
              file: j['file'] as String?,
              fileName: j['fileName'] as String?,
            ),
          ),
          templates: read(
            'templates',
            (j) => ListTemplate(
              id: j['id'] as int,
              name: _name(j['name']),
              content: j['content'] as String,
            ),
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

  static DateTime? _parseDay(Object? value) {
    if (value == null) return null;
    final d = DateTime.parse(value as String);
    return DateTime(d.year, d.month, d.day);
  }

  /// [value] when it is a whole number in range, else null.
  static int? _within(Object? value, int min, int max) =>
      value is int && value >= min && value <= max ? value : null;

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
    'dueTime': t.dueTime,
    'duration': t.duration,
    'deadline': t.deadline == null ? null : _day(t.deadline!),
    'repeat': t.repeat?.encode(),
    'reminders': t.reminders.toList()..sort(),
    'note': t.note,
    'priority': t.priority.name,
    'listId': t.listId,
    'sectionId': t.sectionId,
    'parentId': t.parentId,
    'labelIds': t.labelIds.toList()..sort(),
  };

  static Task _taskFromJson(Map<String, dynamic> j) {
    // Version 1 only knew "high" or not.
    final oldHigh = j['highPriority'] as bool? ?? false;
    return Task(
      id: j['id'] as int,
      title: _name(j['title']),
      done: j['done'] as bool? ?? false,
      createdAt: DateTime.parse(j['createdAt'] as String),
      sortOrder: j['sortOrder'] as int,
      dueDate: _parseDay(j['dueDate']),
      dueTime: _within(j['dueTime'], 0, 24 * 60 - 1),
      duration: _within(j['duration'], 1, 24 * 60),
      deadline: _parseDay(j['deadline']),
      repeat: Repeat.tryDecode(j['repeat'] as String?),
      reminders: {
        for (final m in j['reminders'] as List? ?? const [])
          ?_within(m, 0, 7 * 24 * 60),
      },
      note: j['note'] as String?,
      priority:
          Priority.values.asNameMap()[j['priority']] ??
          (oldHigh ? Priority.high : Priority.none),
      listId: j['listId'] as int?,
      sectionId: j['sectionId'] as int?,
      parentId: j['parentId'] as int?,
      labelIds: {...(j['labelIds'] as List? ?? const []).cast<int>()},
    ).tidied;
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
      filters: data.filters,
      completions: data.completions,
      comments: [
        for (final c in data.comments)
          if (taskParents.containsKey(c.taskId)) c,
      ],
      templates: data.templates,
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
