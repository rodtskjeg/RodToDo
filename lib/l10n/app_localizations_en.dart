// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RodToDo';

  @override
  String get allTasksTitle => 'All tasks';

  @override
  String headerSubtitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      one: '1 open',
      zero: 'nothing open',
    );
    return '$date · $_temp0';
  }

  @override
  String progressLabel(int done, int total) {
    return '$done of $total done';
  }

  @override
  String completedSection(int count) {
    return 'Completed · $count';
  }

  @override
  String get addTaskPlaceholder => 'Add a task…';

  @override
  String get newTaskTitle => 'New task';

  @override
  String get taskFieldLabel => 'Task';

  @override
  String get addTaskAction => 'Add task';

  @override
  String get quickAddHint => 'Enter also saves.';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyBody => 'Add a task below. It stays on this device.';

  @override
  String get swipeComplete => 'Complete';

  @override
  String get swipeReopen => 'Reopen';

  @override
  String get swipeDelete => 'Delete';

  @override
  String taskDeleted(String title) {
    return '“$title” deleted';
  }

  @override
  String taskCompleted(String title) {
    return '“$title” completed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get saveFailed => 'Couldn’t save. Please try again.';

  @override
  String get loadErrorTitle => 'Couldn’t open your tasks';

  @override
  String get loadErrorBody =>
      'RodToDo couldn’t read its storage on this device. Your tasks have not been deleted.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get copyErrorDetails => 'Copy error details';

  @override
  String get errorCopied => 'Error details copied';

  @override
  String overdueLabel(String when) {
    return 'Overdue · $when';
  }

  @override
  String get dueToday => 'Today';

  @override
  String get dueTomorrow => 'Tomorrow';

  @override
  String get dueYesterday => 'Yesterday';

  @override
  String get highPriority => 'High';

  @override
  String markDone(String title) {
    return 'Mark “$title” as done';
  }

  @override
  String markOpen(String title) {
    return 'Mark “$title” as not done';
  }
}
