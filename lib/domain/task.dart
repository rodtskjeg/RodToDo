import 'package:flutter/foundation.dart';

/// How important a task is. Stored by index: add new values at the end only.
enum Priority { none, low, medium, high }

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
    this.priority = Priority.none,
    this.listId,
    this.sectionId,
    this.parentId,
    this.labelIds = const {},
  });

  /// Levels of sub-tasks allowed below a task.
  static const maxSubtaskLevels = 4;

  final int id;
  final String title;
  final bool done;
  final DateTime createdAt;
  final int sortOrder;

  /// Calendar day the task is due, without time of day.
  final DateTime? dueDate;
  final String? note;
  final Priority priority;

  /// Null means the Inbox.
  final int? listId;
  final int? sectionId;

  /// The task this one is a sub-task of.
  final int? parentId;
  final Set<int> labelIds;

  Task copyWith({
    int? id,
    String? title,
    bool? done,
    int? sortOrder,
    DateTime? Function()? dueDate,
    String? Function()? note,
    Priority? priority,
    int? Function()? listId,
    int? Function()? sectionId,
    int? Function()? parentId,
    Set<int>? labelIds,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      createdAt: createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
      dueDate: dueDate != null ? dueDate() : this.dueDate,
      note: note != null ? note() : this.note,
      priority: priority ?? this.priority,
      listId: listId != null ? listId() : this.listId,
      sectionId: sectionId != null ? sectionId() : this.sectionId,
      parentId: parentId != null ? parentId() : this.parentId,
      labelIds: labelIds ?? this.labelIds,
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
      other.priority == priority &&
      other.listId == listId &&
      other.sectionId == sectionId &&
      other.parentId == parentId &&
      setEquals(other.labelIds, labelIds);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    done,
    createdAt,
    sortOrder,
    dueDate,
    note,
    priority,
    listId,
    sectionId,
    parentId,
    Object.hashAllUnordered(labelIds),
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
    this.priority = Priority.none,
    this.listId,
    this.sectionId,
    this.parentId,
    this.labelIds = const {},
  });

  final String title;
  final DateTime? dueDate;
  final String? note;
  final Priority priority;
  final int? listId;
  final int? sectionId;
  final int? parentId;
  final Set<int> labelIds;
}
