import 'dart:async';

import 'package:to_do_app/data/reminder_scheduler.dart';
import 'package:to_do_app/domain/reminder.dart';

/// Remembers what was planned instead of showing notifications.
class FakeReminders implements ReminderScheduler {
  bool allow = true;
  bool failNext = false;
  int asked = 0;
  final planned = <List<Reminder>>[];
  final taps = StreamController<int>();

  @override
  Future<bool> requestPermission() async {
    asked++;
    return allow;
  }

  @override
  Future<void> schedule(List<Reminder> reminders) async {
    if (failNext) {
      failNext = false;
      throw StateError('no notifications');
    }
    planned.add(reminders);
  }

  @override
  Stream<int> get opened => taps.stream;
}
