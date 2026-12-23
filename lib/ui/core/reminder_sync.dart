import 'package:flutter/foundation.dart';

import '../../data/reminder_scheduler.dart';
import '../../domain/reminder.dart';
import '../tasks/task_list_view_model.dart';

/// Keeps the planned notifications equal to the tasks: every change to a
/// task leads here, so no other code has to think about notifications.
class ReminderSync {
  ReminderSync(this._vm, this._scheduler) {
    _vm.addListener(_queue);
  }

  final TaskListViewModel _vm;
  final ReminderScheduler _scheduler;
  List<Reminder>? _planned;
  bool _running = false, _again = false;

  void dispose() => _vm.removeListener(_queue);

  /// Plans everything again, for example after the time zone changed.
  void restart() {
    _planned = null;
    _queue();
  }

  Future<void> _queue() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    do {
      _again = false;
      if (_vm.isLoading || _vm.loadError != null) continue;
      final next = _vm.reminders;
      if (listEquals(next, _planned)) continue;
      try {
        await _scheduler.schedule(next);
        _planned = next;
      } catch (e) {
        // A missing notification must never break the task list.
        debugPrint('Reminders could not be planned: $e');
      }
    } while (_again);
    _running = false;
  }
}
