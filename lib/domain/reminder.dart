import 'package:flutter/foundation.dart';

import 'task.dart';

/// One notification to show at [at], local time.
@immutable
class Reminder {
  const Reminder({required this.taskId, required this.title, required this.at});

  final int taskId;
  final String title;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.taskId == taskId &&
      other.title == title &&
      other.at == at;

  @override
  int get hashCode => Object.hash(taskId, title, at);

  @override
  String toString() => 'Reminder($taskId, $at)';
}

/// The next reminders after [now], soonest first. iOS keeps only 64 pending
/// notifications per app, so [limit] stays below that.
List<Reminder> upcomingReminders(
  Iterable<Task> tasks,
  DateTime now, {
  int limit = 60,
}) {
  final out = [
    for (final t in tasks)
      if (!t.done && t.dueAt != null)
        for (final before in t.reminders)
          Reminder(
            taskId: t.id,
            title: t.title,
            // Calendar maths, so 9:00 stays 9:00 across clock changes.
            at: DateTime(
              t.dueDate!.year,
              t.dueDate!.month,
              t.dueDate!.day,
              0,
              t.dueTime! - before,
            ),
          ),
  ]..removeWhere((r) => !r.at.isAfter(now));
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(limit).toList();
}
