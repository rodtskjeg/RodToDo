import 'package:flutter/foundation.dart';

import 'task.dart';

enum TaskSort { manual, date, priority, name, created }

enum TaskGrouping { none, date, priority, label }

/// How one list is shown.
@immutable
class ViewOptions {
  const ViewOptions({
    this.sort = TaskSort.manual,
    this.group = TaskGrouping.none,
    this.board = false,
  });

  final TaskSort sort;
  final TaskGrouping group;

  /// Columns side by side instead of one list.
  final bool board;

  /// Tasks can be moved up and down by hand.
  bool get isManual => sort == TaskSort.manual && group == TaskGrouping.none;

  ViewOptions copyWith({TaskSort? sort, TaskGrouping? group, bool? board}) =>
      ViewOptions(
        sort: sort ?? this.sort,
        group: group ?? this.group,
        board: board ?? this.board,
      );

  String encode() => '${sort.name},${group.name},${board ? 'board' : 'list'}';

  static ViewOptions decode(String? text) {
    final parts = text?.split(',') ?? const [];
    if (parts.length != 3) return const ViewOptions();
    return ViewOptions(
      sort: TaskSort.values.asNameMap()[parts[0]] ?? TaskSort.manual,
      group: TaskGrouping.values.asNameMap()[parts[1]] ?? TaskGrouping.none,
      board: parts[2] == 'board',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ViewOptions && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}

/// Tasks under one heading. Only the field that was grouped by is set; none
/// is set for "no date" and for an ungrouped list.
class TaskGroup {
  TaskGroup({this.overdue = false, this.day, this.priority, this.label = ''});

  final bool overdue;
  final DateTime? day;
  final Priority? priority;
  final String label;
  final tasks = <Task>[];
}

/// Sorts and groups [tasks], which come in manual order. [labelText] gives a
/// task's labels as one text; tasks with the same labels form a group.
List<TaskGroup> arrange(
  List<Task> tasks,
  ViewOptions options, {
  required DateTime today,
  required String Function(Task) labelText,
}) {
  final place = {for (final (i, t) in tasks.indexed) t.id: i};
  int byDate(Task a, Task b) {
    final x = a.day, y = b.day;
    if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
    final day = x.compareTo(y);
    return day != 0
        ? day
        : (a.dueTime ?? 24 * 60).compareTo(b.dueTime ?? 24 * 60);
  }

  final sorted = [...tasks]
    ..sort((a, b) {
      final order = switch (options.sort) {
        TaskSort.manual => 0,
        TaskSort.date => byDate(a, b),
        TaskSort.priority => b.priority.index.compareTo(a.priority.index),
        TaskSort.name => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        TaskSort.created => b.createdAt.compareTo(a.createdAt),
      };
      return order != 0 ? order : place[a.id]!.compareTo(place[b.id]!);
    });

  final groups = <Object?, TaskGroup>{};
  for (final t in sorted) {
    final day = t.day;
    final late = day != null && day.isBefore(today);
    final (Object? key, TaskGroup Function() create) = switch (options.group) {
      TaskGrouping.none => (null, TaskGroup.new),
      TaskGrouping.date =>
        late
            ? ('late', () => TaskGroup(overdue: true))
            : (day, () => TaskGroup(day: day)),
      TaskGrouping.priority => (
        t.priority,
        () => TaskGroup(priority: t.priority),
      ),
      TaskGrouping.label => (
        labelText(t),
        () => TaskGroup(label: labelText(t)),
      ),
    };
    groups.putIfAbsent(key, create).tasks.add(t);
  }
  return groups.values.toList()..sort(
    (a, b) => switch (options.group) {
      TaskGrouping.none => 0,
      TaskGrouping.date =>
        a.overdue || b.overdue
            ? (a.overdue ? -1 : 1)
            : byDate(a.tasks.first, b.tasks.first),
      TaskGrouping.priority => b.priority!.index.compareTo(a.priority!.index),
      TaskGrouping.label =>
        a.label.isEmpty || b.label.isEmpty
            ? (a.label.isEmpty ? 1 : -1)
            : a.label.toLowerCase().compareTo(b.label.toLowerCase()),
    },
  );
}
