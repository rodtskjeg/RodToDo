// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String loadErrorBody(String app) {
    return '$app couldn’t read its storage on this device. Your tasks have not been deleted.';
  }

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
  String privacyNote(String app) {
    return '$app keeps your tasks on this device only. No account, no tracking.';
  }

  @override
  String get importConfirmTitle => 'Replace your tasks?';

  @override
  String importConfirmBody(int current, int count) {
    return 'This replaces your $current tasks and all lists with $count tasks from the file.';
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
  String importFailed(String app) {
    return 'This file is not a $app export.';
  }

  @override
  String exportSubject(String app) {
    return '$app tasks';
  }

  @override
  String taskMenuLabel(String title) {
    return 'Actions for “$title”';
  }

  @override
  String get viewLists => 'Lists';

  @override
  String get listsTitle => 'Lists';

  @override
  String listsSubtitle(int open, int lists) {
    String _temp0 = intl.Intl.pluralLogic(
      lists,
      locale: localeName,
      other: '$lists lists',
      one: '1 list',
      zero: 'no lists yet',
    );
    return '$open open · $_temp0';
  }

  @override
  String get inbox => 'Inbox';

  @override
  String get myListsSection => 'My lists';

  @override
  String get moreSection => 'More';

  @override
  String get labelsTitle => 'Labels';

  @override
  String get archiveTitle => 'Archive';

  @override
  String get newList => 'New list';

  @override
  String get editList => 'Edit list';

  @override
  String get createList => 'Create list';

  @override
  String get saveAction => 'Save';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Give it a name';

  @override
  String colourLabel(String name) {
    return 'Colour · $name';
  }

  @override
  String get colourBlue => 'Blue';

  @override
  String get colourViolet => 'Violet';

  @override
  String get colourMint => 'Mint';

  @override
  String get colourAmber => 'Amber';

  @override
  String get colourRose => 'Rose';

  @override
  String get colourSlate => 'Slate';

  @override
  String get insideLabel => 'Inside';

  @override
  String get insideNone => 'No other list';

  @override
  String get favouriteLabel => 'Show in favourites';

  @override
  String get favouriteOn => 'Favourite';

  @override
  String listInside(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      zero: 'nothing open',
    );
    return 'In $name · $_temp0';
  }

  @override
  String get listActions => 'List actions';

  @override
  String addToList(String name) {
    return 'Add to $name…';
  }

  @override
  String get emptyListTitle => 'This list is empty';

  @override
  String get emptyListBody => 'Add a task below, or start with a section.';

  @override
  String get emptyInboxBody => 'Tasks without a list land here.';

  @override
  String get addFavourite => 'Add to favourites';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get duplicate => 'Duplicate';

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String duplicated(String name) {
    return '“$name” duplicated';
  }

  @override
  String get archiveAction => 'Archive';

  @override
  String archived(String name) {
    return '“$name” archived';
  }

  @override
  String get restoreAction => 'Restore';

  @override
  String restored(String name) {
    return '“$name” restored';
  }

  @override
  String archiveSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lists, hidden everywhere else',
      one: '1 list, hidden everywhere else',
      zero: 'Nothing archived',
    );
    return '$_temp0';
  }

  @override
  String get emptyArchiveTitle => 'The archive is empty';

  @override
  String get emptyArchiveBody =>
      'Archive a list to hide it without losing its tasks.';

  @override
  String taskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String sectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections',
      one: '1 section',
    );
    return '$_temp0';
  }

  @override
  String get deleteList => 'Delete list';

  @override
  String deleteNamedTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String deleteListBody(String sections, String tasks) {
    return 'This also deletes what is in it: $sections, $tasks. To keep them, archive the list instead.';
  }

  @override
  String get archiveInstead => 'Archive instead';

  @override
  String get addSection => 'Add section';

  @override
  String get renameSection => 'Rename section';

  @override
  String get deleteSection => 'Delete section';

  @override
  String deleteSectionBody(String tasks) {
    return 'This also deletes its tasks: $tasks.';
  }

  @override
  String sectionActions(String name) {
    return 'Actions for “$name”';
  }

  @override
  String foldSection(String name) {
    return 'Fold “$name”';
  }

  @override
  String unfoldSection(String name) {
    return 'Unfold “$name”';
  }

  @override
  String deletedNamed(String name) {
    return '“$name” deleted';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String get priorityNone => 'None';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get menuSetPriority => 'Set priority';

  @override
  String get menuMoveToList => 'Move to list';

  @override
  String movedTo(String name) {
    return 'Moved to $name';
  }

  @override
  String get listLabel => 'List';

  @override
  String get sectionLabel => 'Section';

  @override
  String get noSection => 'No section';

  @override
  String get labelsNone => 'None';

  @override
  String subtasksSection(int done, int total) {
    return 'Sub-tasks · $done of $total';
  }

  @override
  String get subtasksEmpty => 'Sub-tasks';

  @override
  String subtaskProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get addSubtask => 'Add sub-task';

  @override
  String get newLabel => 'New label';

  @override
  String get renameLabel => 'Rename label';

  @override
  String get deleteLabel => 'Delete label';

  @override
  String get labelTaken => 'This label already exists';

  @override
  String get labelActions => 'Label actions';

  @override
  String get findOrCreate => 'Find or create';

  @override
  String createNamed(String name) {
    return 'Create “$name”';
  }

  @override
  String get doneAction => 'Done';

  @override
  String labelsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '1 label',
      zero: 'No labels yet',
    );
    return '$_temp0';
  }

  @override
  String get emptyLabelsTitle => 'No labels yet';

  @override
  String get emptyLabelsBody =>
      'Labels group tasks across lists, like “phone” or “quick”.';

  @override
  String get emptyLabelTitle => 'Nothing open here';

  @override
  String get emptyLabelBody => 'Open tasks with this label show up here.';

  @override
  String addWithLabel(String name) {
    return 'Add with label $name…';
  }

  @override
  String labelSubtitle(int count, int lists) {
    String _temp0 = intl.Intl.pluralLogic(
      lists,
      locale: localeName,
      other: '$lists lists',
      one: '1 list',
    );
    return '$count open in $_temp0';
  }

  @override
  String get timeLabel => 'Time';

  @override
  String get timePick => 'Pick a time…';

  @override
  String get timeNone => 'No time';

  @override
  String get durationLabel => 'Duration';

  @override
  String get durationNone => 'Not set';

  @override
  String get deadlineLabel => 'Deadline';

  @override
  String get deadlineNone => 'No deadline';

  @override
  String deadlineBy(String day) {
    return 'Deadline: $day';
  }

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get repeatNone => 'Does not repeat';

  @override
  String get repeatCustom => 'Custom…';

  @override
  String get repeatEveryDay => 'Every day';

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryWeek => 'Every week';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryMonth => 'Every month';

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryYear => 'Every year';

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
    );
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'Monday to Friday';

  @override
  String repeatFromDone(String rule) {
    return '$rule, after completion';
  }

  @override
  String get repeatFromDoneLabel => 'Count from completion';

  @override
  String get repeatLess => 'Less';

  @override
  String get repeatMore => 'More';

  @override
  String repeatNext(String title, String day) {
    return '“$title” done. Next: $day';
  }

  @override
  String get unitDay => 'Days';

  @override
  String get unitWeek => 'Weeks';

  @override
  String get unitMonth => 'Months';

  @override
  String get unitYear => 'Years';

  @override
  String lengthMinutes(int count) {
    return '$count min';
  }

  @override
  String lengthHours(int count) {
    return '$count h';
  }

  @override
  String lengthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get remindersLabel => 'Reminders';

  @override
  String get remindersNone => 'None';

  @override
  String get reminderAtTime => 'At the set time';

  @override
  String reminderBefore(String length) {
    return '$length before';
  }

  @override
  String get remindersOff =>
      'Notifications are off for this app. You can turn them on in the phone’s settings.';

  @override
  String get autoReminder => 'Remind at the set time';

  @override
  String get keepAsTyped => 'Keep as text';

  @override
  String get readText => 'Read dates';

  @override
  String get quickAddExample => 'For example “Call Anna tomorrow at 9 #Work”';

  @override
  String get viewOptions => 'View';

  @override
  String get layoutLabel => 'Layout';

  @override
  String get layoutList => 'List';

  @override
  String get layoutBoard => 'Board';

  @override
  String get sortLabel => 'Sort by';

  @override
  String get sortManual => 'My order';

  @override
  String get sortDate => 'Date';

  @override
  String get sortName => 'Name';

  @override
  String get sortCreated => 'Newest first';

  @override
  String get groupLabel => 'Group by';

  @override
  String get groupNone => 'No groups';

  @override
  String get overdue => 'Overdue';

  @override
  String get noDate => 'No date';

  @override
  String get noLabel => 'No label';

  @override
  String get anyDate => 'Any date';

  @override
  String get next7Days => 'Next 7 days';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchLabel => 'Search titles and notes';

  @override
  String get searchHintTitle => 'Find any task';

  @override
  String get searchHintBody =>
      'Type a word, or narrow it down with the chips above.';

  @override
  String get nothingFoundTitle => 'Nothing found';

  @override
  String get nothingFoundBody => 'Try fewer words or fewer chips.';

  @override
  String get clearText => 'Clear text';

  @override
  String get completedLabel => 'Completed';

  @override
  String get filtersSection => 'Filters';

  @override
  String get saveFilter => 'Save as filter';

  @override
  String get saveChanges => 'Save changes';

  @override
  String filterSaved(String name) {
    return 'Filter “$name” saved';
  }

  @override
  String get filterActions => 'Filter actions';

  @override
  String get renameFilter => 'Rename filter';

  @override
  String get deleteFilter => 'Delete filter';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarEmpty => 'Nothing planned for this day.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get selectAction => 'Select';

  @override
  String selectNamed(String title) {
    return 'Select “$title”';
  }

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get endSelection => 'End selection';

  @override
  String get addLabels => 'Add labels';

  @override
  String tasksChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks changed',
      one: '1 task changed',
    );
    return '$_temp0';
  }

  @override
  String get accentLabel => 'Colour';

  @override
  String get accentDefault => 'Standard';

  @override
  String get colourTeal => 'Teal';

  @override
  String get swipesSection => 'Swipes';

  @override
  String get swipeRightLabel => 'Swipe right';

  @override
  String get swipeLeftLabel => 'Swipe left';

  @override
  String get swipeNothing => 'Nothing';

  @override
  String get backupsLabel => 'Backups';

  @override
  String get backupsDaily => 'Daily, on this phone';

  @override
  String get noBackups => 'There are no backups yet.';

  @override
  String get backupFailed =>
      'Nothing was replaced, because your current tasks could not be backed up first.';

  @override
  String get progressTitle => 'Progress';

  @override
  String doneToday(int count) {
    return '$count done today';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
      zero: 'Reach your goal to start a streak',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get goalLabel => 'Daily goal';

  @override
  String get goalOff => 'No goal';

  @override
  String goalLine(int count) {
    return 'Line: goal of $count a day';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get clearHistory => 'Clear';

  @override
  String get historyCleared => 'History cleared';

  @override
  String get historyEmptyTitle => 'Nothing completed yet';

  @override
  String get historyEmptyBody =>
      'Completed tasks appear here, even after you delete them.';

  @override
  String get commentsTitle => 'Comments and files';

  @override
  String get commentLabel => 'Comment';

  @override
  String get addComment => 'Add comment';

  @override
  String get attachFile => 'Attach file';

  @override
  String get attachFailed => 'The file could not be attached.';

  @override
  String get fileMissing => 'This file is not on this phone.';

  @override
  String get deleteComment => 'Delete comment';

  @override
  String get commentDeleted => 'Comment deleted';

  @override
  String get templatesTitle => 'Templates';

  @override
  String get templatesSubtitle => 'Tap one to make a new list from it.';

  @override
  String get ownTemplates => 'Your templates';

  @override
  String get builtInTemplates => 'Ready to use';

  @override
  String get saveAsTemplate => 'Save as template';

  @override
  String templateSaved(String name) {
    return 'Template “$name” saved';
  }

  @override
  String deleteTemplate(String name) {
    return 'Delete template “$name”';
  }

  @override
  String get templateTrip => 'Trip';

  @override
  String get templateTripTasks =>
      '# Before\n- Book the journey\n- Book a place to stay\n- Check passport and papers\n# Pack\n- Clothes\n- Chargers\n- Medicine\n# Last day\n- Empty the fridge\n- Turn off lights and heating';

  @override
  String get templateEvent => 'Event';

  @override
  String get templateEventTasks =>
      '# Plan\n- Choose a date\n- Write the guest list\n- Send invitations\n# Place and food\n- Find a place\n- Order food and drinks\n# On the day\n- Set up the room\n- Welcome the guests';

  @override
  String get templateReview => 'Weekly review';

  @override
  String get templateReviewTasks =>
      '- Empty the Inbox\n- Look at what is overdue\n- Check the next seven days\n- Choose three goals for the week';

  @override
  String get widgetEmpty => 'Nothing left for today';
}
