import 'package:flutter/foundation.dart';

/// A single to-do item. Immutable; use [copyWith] to change it.
@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.sortOrder,
    this.done = false,
    this.dueDate,
    this.note,
    this.highPriority = false,
  });

  final int id;
  final String title;
  final bool done;
  final DateTime createdAt;
  final int sortOrder;

  /// Calendar day the task is due, without time of day.
  final DateTime? dueDate;
  final String? note;
  final bool highPriority;

  Task copyWith({
    String? title,
    bool? done,
    int? sortOrder,
    DateTime? Function()? dueDate,
    String? Function()? note,
    bool? highPriority,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      done: done ?? this.done,
      createdAt: createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
      dueDate: dueDate != null ? dueDate() : this.dueDate,
      note: note != null ? note() : this.note,
      highPriority: highPriority ?? this.highPriority,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.done == done &&
      other.createdAt == createdAt &&
      other.sortOrder == sortOrder &&
      other.dueDate == dueDate &&
      other.note == note &&
      other.highPriority == highPriority;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    done,
    createdAt,
    sortOrder,
    dueDate,
    note,
    highPriority,
  );

  @override
  String toString() => 'Task($id, "$title", done: $done)';
}

/// The fields a user can set when creating a task.
@immutable
class TaskDraft {
  const TaskDraft({
    required this.title,
    this.dueDate,
    this.note,
    this.highPriority = false,
  });

  final String title;
  final DateTime? dueDate;
  final String? note;
  final bool highPriority;
}
