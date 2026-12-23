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

  @override
  String get viewToday => 'Today';

  @override
  String get viewUpcoming => 'Upcoming';

  @override
  String get viewAll => 'All';

  @override
  String get todayTitle => 'Today';

  @override
  String get upcomingTitle => 'Upcoming';

  @override
  String upcomingSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks planned',
      one: '1 task planned',
      zero: 'Nothing planned',
    );
    return '$_temp0';
  }

  @override
  String allSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      one: '1 open',
      zero: 'Nothing open',
    );
    return '$_temp0';
  }

  @override
  String get emptyTodayTitle => 'Nothing due today';

  @override
  String get emptyTodayBody => 'Add a task below, or enjoy the free time.';

  @override
  String get emptyUpcomingTitle => 'Nothing planned';

  @override
  String get emptyUpcomingBody => 'Tasks with a future due date show up here.';

  @override
  String get clearCompleted => 'Clear';

  @override
  String completedCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed tasks cleared',
      one: '1 completed task cleared',
    );
    return '$_temp0';
  }

  @override
  String get chipDate => 'Date';

  @override
  String get chipPriority => 'Priority';

  @override
  String get dateNone => 'No date';

  @override
  String get dateNextWeek => 'Next week';

  @override
  String get datePick => 'Pick a date…';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuSetDue => 'Set due date';

  @override
  String get menuMoveUp => 'Move up';

  @override
  String get menuMoveDown => 'Move down';

  @override
  String get editTaskTitle => 'Edit task';

  @override
  String get titleLabel => 'Title';

  @override
  String get noteLabel => 'Note';

  @override
  String get notePlaceholder => 'Add a note';

  @override
  String get dueDateLabel => 'Due date';

  @override
  String get priorityLabel => 'Priority';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get markAsDone => 'Mark as done';

  @override
  String get markAsOpen => 'Mark as not done';

  @override
  String createdNote(String date) {
    return 'Created $date · changes save automatically';
  }

  @override
  String get titleRequired => 'Give the task a title';

  @override
  String get deleteTask => 'Delete task';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get dataSection => 'Your data';

  @override
  String get exportLabel => 'Export tasks';

  @override
  String get importLabel => 'Import tasks';

  @override
  String get jsonFile => 'JSON file';

  @override
  String get aboutSection => 'About';

  @override
  String get versionLabel => 'Version';

  @override
  String get licensesLabel => 'Licenses';

  @override
  String get privacyNote =>
      'RodToDo keeps your tasks on this device only. No account, no tracking.';

  @override
  String get importConfirmTitle => 'Replace your tasks?';

  @override
  String importConfirmBody(int current, int count) {
    return 'This replaces your $current tasks with $count tasks from the file.';
  }

  @override
  String get replace => 'Replace';

  @override
  String get cancel => 'Cancel';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks imported',
      one: '1 task imported',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'This file is not a RodToDo export.';

  @override
  String get exportSubject => 'RodToDo tasks';

  @override
  String taskMenuLabel(String title) {
    return 'Actions for “$title”';
  }
}
