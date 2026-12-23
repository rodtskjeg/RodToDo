import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'task.dart';

enum DueFilter { overdue, today, week, none }

/// What to search for. Empty parts do not limit the result; parts combine
/// with "and", choices within one part with "or".
@immutable
class TaskQuery {
  const TaskQuery({
    this.text = '',
    this.due,
    this.priorities = const {},
    this.labelIds = const {},
    this.listIds = const {},
    this.done = false,
  });

  /// Stands for the Inbox in [listIds]; stored ids start at 1.
  static const inbox = 0;

  final String text;
  final DueFilter? due;
  final Set<Priority> priorities;
  final Set<int> labelIds, listIds;

  /// Finds completed tasks instead of open ones.
  final bool done;

  bool get isEmpty => this == const TaskQuery();

  TaskQuery copyWith({
    String? text,
    DueFilter? Function()? due,
    Set<Priority>? priorities,
    Set<int>? labelIds,
    Set<int>? listIds,
    bool? done,
  }) => TaskQuery(
    text: text ?? this.text,
    due: due != null ? due() : this.due,
    priorities: priorities ?? this.priorities,
    labelIds: labelIds ?? this.labelIds,
    listIds: listIds ?? this.listIds,
    done: done ?? this.done,
  );

  /// Every word of [text] must be in the title or note.
  bool matches(Task t, DateTime today) {
    if (t.done != done) return false;
    if (priorities.isNotEmpty && !priorities.contains(t.priority)) return false;
    if (labelIds.isNotEmpty && !t.labelIds.any(labelIds.contains)) return false;
    if (listIds.isNotEmpty && !listIds.contains(t.listId ?? inbox)) {
      return false;
    }
    final day = t.day;
    final inTime = switch (due) {
      null => true,
      DueFilter.none => day == null,
      DueFilter.overdue => day != null && day.isBefore(today),
      DueFilter.today => day == today,
      DueFilter.week =>
        day != null &&
            !day.isBefore(today) &&
            day.isBefore(DateTime(today.year, today.month, today.day + 7)),
    };
    if (!inTime) return false;
    final content = '${t.title}\n${t.note ?? ''}'.toLowerCase();
    return text
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every((word) => content.contains(word));
  }

  Map<String, Object?> toJson() => {
    if (text.isNotEmpty) 'text': text,
    if (due != null) 'due': due!.name,
    if (priorities.isNotEmpty)
      'priorities': [
        for (final p in Priority.values)
          if (priorities.contains(p)) p.name,
      ],
    if (labelIds.isNotEmpty) 'labelIds': labelIds.toList()..sort(),
    if (listIds.isNotEmpty) 'listIds': listIds.toList()..sort(),
    if (done) 'done': true,
  };

  /// Unknown or broken parts are left out.
  factory TaskQuery.fromJson(Object? json) {
    if (json is! Map) return const TaskQuery();
    List<T> all<T>(String key) => switch (json[key]) {
      final List<dynamic> x => x.whereType<T>().toList(),
      _ => <T>[],
    };
    final text = json['text'];
    return TaskQuery(
      text: text is String ? text : '',
      due: DueFilter.values.asNameMap()[json['due']],
      priorities: {
        for (final name in all<String>('priorities'))
          ?Priority.values.asNameMap()[name],
      },
      labelIds: {...all<int>('labelIds')},
      listIds: {...all<int>('listIds')},
      done: json['done'] == true,
    );
  }

  String encode() => jsonEncode(toJson());

  static TaskQuery decode(String text) {
    try {
      return TaskQuery.fromJson(jsonDecode(text));
    } on FormatException {
      return const TaskQuery();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is TaskQuery && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}

/// A query the user kept under a name.
@immutable
class SavedFilter {
  const SavedFilter({
    required this.id,
    required this.name,
    required this.query,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final TaskQuery query;
  final int sortOrder;

  SavedFilter copyWith({String? name, TaskQuery? query}) => SavedFilter(
    id: id,
    name: name ?? this.name,
    query: query ?? this.query,
    sortOrder: sortOrder,
  );

  @override
  bool operator ==(Object other) =>
      other is SavedFilter &&
      other.id == id &&
      other.name == name &&
      other.query == query &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(id, name, query, sortOrder);
}
