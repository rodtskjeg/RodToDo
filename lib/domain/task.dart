import 'package:flutter/foundation.dart';

import 'repeat.dart';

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
    this.dueTime,
    this.duration,
    this.deadline,
    this.repeat,
    this.reminders = const {},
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

  /// Minutes after midnight on [dueDate].
  final int? dueTime;

  /// Planned length in minutes, from [dueTime].
  final int? duration;

  /// Calendar day the task must be finished by, apart from [dueDate].
  final DateTime? deadline;
  final Repeat? repeat;

  /// Minutes before [dueTime] at which to notify.
  final Set<int> reminders;
  final String? note;
  final Priority priority;

  /// Null means the Inbox.
  final int? listId;
  final int? sectionId;

  /// The task this one is a sub-task of.
  final int? parentId;
  final Set<int> labelIds;

  /// Due date and time, or null when no time is set.
  DateTime? get dueAt => dueDate == null || dueTime == null
      ? null
      : DateTime(dueDate!.year, dueDate!.month, dueDate!.day, 0, dueTime!);

  /// The day this task shows up under: due date or deadline, whichever is
  /// first.
  DateTime? get day {
    final due = dueDate, end = deadline;
    final first = due == null || (end != null && end.isBefore(due)) ? end : due;
    return first == null ? null : DateTime(first.year, first.month, first.day);
  }

  /// Drops what makes no sense alone: a repeat or time without a date, a
  /// duration or reminder without a time.
  Task get tidied {
    final hasTime = dueDate != null && dueTime != null;
    return copyWith(
      dueTime: () => hasTime ? dueTime : null,
      duration: () => hasTime ? duration : null,
      repeat: () => dueDate == null ? null : repeat,
      reminders: hasTime ? reminders : const {},
    );
  }

  /// This task on another day; "every month" follows the new day.
  Task withDue(DateTime? day) => copyWith(
    dueDate: () => day,
    repeat: () => day == null ? null : repeat?.startingOn(day),
  ).tidied;

  /// This task with another rule. Moves the date to one that fits the rule.
  Task withRepeat(Repeat? rule, DateTime today) {
    if (rule == null) return copyWith(repeat: () => null);
    final day = rule.firstFrom(dueDate ?? today);
    return copyWith(dueDate: () => day, repeat: () => rule.startingOn(day));
  }

  Task copyWith({
    int? id,
    String? title,
    bool? done,
    int? sortOrder,
    DateTime? Function()? dueDate,
    int? Function()? dueTime,
    int? Function()? duration,
    DateTime? Function()? deadline,
    Repeat? Function()? repeat,
    Set<int>? reminders,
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
      dueTime: dueTime != null ? dueTime() : this.dueTime,
      duration: duration != null ? duration() : this.duration,
      deadline: deadline != null ? deadline() : this.deadline,
      repeat: repeat != null ? repeat() : this.repeat,
      reminders: reminders ?? this.reminders,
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
      other.dueTime == dueTime &&
      other.duration == duration &&
      other.deadline == deadline &&
      other.repeat == repeat &&
      setEquals(other.reminders, reminders) &&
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
    dueTime,
    duration,
    deadline,
    repeat,
    Object.hashAllUnordered(reminders),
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
    this.dueTime,
    this.duration,
    this.deadline,
    this.repeat,
    this.reminders = const {},
    this.note,
    this.priority = Priority.none,
    this.listId,
    this.sectionId,
    this.parentId,
    this.labelIds = const {},
  });

  final String title;
  final DateTime? dueDate;
  final int? dueTime;
  final int? duration;
  final DateTime? deadline;
  final Repeat? repeat;
  final Set<int> reminders;
  final String? note;
  final Priority priority;
  final int? listId;
  final int? sectionId;
  final int? parentId;
  final Set<int> labelIds;

  TaskDraft withTitle(String title) => _copy(title: title);
  TaskDraft withLabels(Set<int> ids) => _copy(labelIds: ids);

  TaskDraft _copy({String? title, Set<int>? labelIds}) => TaskDraft(
    title: title ?? this.title,
    dueDate: dueDate,
    dueTime: dueTime,
    duration: duration,
    deadline: deadline,
    repeat: repeat,
    reminders: reminders,
    note: note,
    priority: priority,
    listId: listId,
    sectionId: sectionId,
    parentId: parentId,
    labelIds: labelIds ?? this.labelIds,
  );

  /// The task to store for this draft.
  Task toTask({
    required int id,
    required DateTime createdAt,
    required int sortOrder,
  }) => Task(
    id: id,
    title: title,
    createdAt: createdAt,
    sortOrder: sortOrder,
    dueDate: dueDate,
    dueTime: dueTime,
    duration: duration,
    deadline: deadline,
    repeat: repeat,
    reminders: reminders,
    note: note,
    priority: priority,
    listId: listId,
    sectionId: sectionId,
    parentId: parentId,
    labelIds: labelIds,
  ).tidied;
}
