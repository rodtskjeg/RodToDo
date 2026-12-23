import 'dart:convert';

import '../domain/task.dart';

/// JSON format for export and import.
///
/// ```json
/// {"app": "RodToDo", "version": 1, "exportedAt": "...", "tasks": [...]}
/// ```
abstract final class TaskJson {
  static const version = 1;

  static String encode(List<Task> tasks, {required DateTime exportedAt}) {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'RodToDo',
      'version': version,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'tasks': [for (final t in tasks) _taskToJson(t)],
    });
  }

  /// Throws [FormatException] when [source] is not a valid export.
  static List<Task> decode(String source) {
    final Object? root;
    try {
      root = jsonDecode(source);
    } on FormatException {
      throw const FormatException('Not a JSON file');
    }
    if (root is! Map || root['app'] != 'RodToDo') {
      throw const FormatException('Not a RodToDo export');
    }
    final v = root['version'];
    if (v is! int || v > version) {
      throw const FormatException('Unsupported export version');
    }
    final list = root['tasks'];
    if (list is! List) throw const FormatException('Missing tasks');
    try {
      return [for (final t in list) _taskFromJson(t as Map<String, dynamic>)];
    } catch (_) {
      throw const FormatException('Broken task entry');
    }
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Map<String, Object?> _taskToJson(Task t) => {
    'id': t.id,
    'title': t.title,
    'done': t.done,
    'createdAt': t.createdAt.toUtc().toIso8601String(),
    'sortOrder': t.sortOrder,
    'dueDate': t.dueDate == null ? null : _day(t.dueDate!),
    'note': t.note,
    'highPriority': t.highPriority,
  };

  static Task _taskFromJson(Map<String, dynamic> j) {
    final title = (j['title'] as String).trim();
    if (title.isEmpty) throw const FormatException('Empty title');
    final due = j['dueDate'] as String?;
    final dueParsed = due == null ? null : DateTime.parse(due);
    return Task(
      id: j['id'] as int,
      title: title,
      done: j['done'] as bool? ?? false,
      createdAt: DateTime.parse(j['createdAt'] as String),
      sortOrder: j['sortOrder'] as int,
      dueDate: dueParsed == null
          ? null
          : DateTime(dueParsed.year, dueParsed.month, dueParsed.day),
      note: j['note'] as String?,
      highPriority: j['highPriority'] as bool? ?? false,
    );
  }
}
