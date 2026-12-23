import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @allTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get allTasksTitle;

  /// No description provided for @headerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · {count, plural, =0{nothing open} =1{1 open} other{{count} open}}'**
  String headerSubtitle(String date, int count);

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String progressLabel(int done, int total);

  /// No description provided for @completedSection.
  ///
  /// In en, this message translates to:
  /// **'Completed · {count}'**
  String completedSection(int count);

  /// No description provided for @addTaskPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add a task…'**
  String get addTaskPlaceholder;

  /// No description provided for @newTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTaskTitle;

  /// No description provided for @taskFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskFieldLabel;

  /// No description provided for @addTaskAction.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTaskAction;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a task below. It stays on this device.'**
  String get emptyBody;

  /// No description provided for @swipeComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get swipeComplete;

  /// No description provided for @swipeReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get swipeReopen;

  /// No description provided for @swipeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get swipeDelete;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'“{title}” deleted'**
  String taskDeleted(String title);

  /// No description provided for @taskCompleted.
  ///
  /// In en, this message translates to:
  /// **'“{title}” completed'**
  String taskCompleted(String title);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Please try again.'**
  String get saveFailed;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your tasks'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'{app} couldn’t read its storage on this device. Your tasks have not been deleted.'**
  String loadErrorBody(String app);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @copyErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy error details'**
  String get copyErrorDetails;

  /// No description provided for @errorCopied.
  ///
  /// In en, this message translates to:
  /// **'Error details copied'**
  String get errorCopied;

  /// No description provided for @overdueLabel.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {when}'**
  String overdueLabel(String when);

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dueYesterday;

  /// No description provided for @highPriority.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get highPriority;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark “{title}” as done'**
  String markDone(String title);

  /// No description provided for @markOpen.
  ///
  /// In en, this message translates to:
  /// **'Mark “{title}” as not done'**
  String markOpen(String title);

  /// No description provided for @viewToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get viewToday;

  /// No description provided for @viewUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get viewUpcoming;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @upcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingTitle;

  /// No description provided for @upcomingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing planned} =1{1 task planned} other{{count} tasks planned}}'**
  String upcomingSubtitle(int count);

  /// No description provided for @allSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing open} =1{1 open} other{{count} open}}'**
  String allSubtitle(int count);

  /// No description provided for @emptyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get emptyTodayTitle;

  /// No description provided for @emptyTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Add a task below, or enjoy the free time.'**
  String get emptyTodayBody;

  /// No description provided for @emptyUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get emptyUpcomingTitle;

  /// No description provided for @emptyUpcomingBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks with a future due date show up here.'**
  String get emptyUpcomingBody;

  /// No description provided for @clearCompleted.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearCompleted;

  /// No description provided for @completedCleared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 completed task cleared} other{{count} completed tasks cleared}}'**
  String completedCleared(int count);

  /// No description provided for @chipDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get chipDate;

  /// No description provided for @chipPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get chipPriority;

  /// No description provided for @dateNone.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get dateNone;

  /// No description provided for @dateNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dateNextWeek;

  /// No description provided for @datePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date…'**
  String get datePick;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// No description provided for @menuSetDue.
  ///
  /// In en, this message translates to:
  /// **'Set due date'**
  String get menuSetDue;

  /// No description provided for @menuMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get menuMoveUp;

  /// No description provided for @menuMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get menuMoveDown;

  /// No description provided for @editTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTaskTitle;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @notePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get notePlaceholder;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDateLabel;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityLabel;

  /// No description provided for @markAsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markAsDone;

  /// No description provided for @markAsOpen.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get markAsOpen;

  /// No description provided for @createdNote.
  ///
  /// In en, this message translates to:
  /// **'Created {date} · changes save automatically'**
  String createdNote(String date);

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the task a title'**
  String get titleRequired;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTask;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get dataSection;

  /// No description provided for @exportLabel.
  ///
  /// In en, this message translates to:
  /// **'Export tasks'**
  String get exportLabel;

  /// No description provided for @importLabel.
  ///
  /// In en, this message translates to:
  /// **'Import tasks'**
  String get importLabel;

  /// No description provided for @jsonFile.
  ///
  /// In en, this message translates to:
  /// **'JSON file'**
  String get jsonFile;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @licensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licensesLabel;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'{app} keeps your tasks on this device only. No account, no tracking.'**
  String privacyNote(String app);

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your tasks?'**
  String get importConfirmTitle;

  /// No description provided for @importConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces your {current} tasks and all lists with {count} tasks from the file.'**
  String importConfirmBody(int current, int count);

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task imported} other{{count} tasks imported}}'**
  String importDone(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'This file is not a {app} export.'**
  String importFailed(String app);

  /// No description provided for @exportSubject.
  ///
  /// In en, this message translates to:
  /// **'{app} tasks'**
  String exportSubject(String app);

  /// No description provided for @taskMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Actions for “{title}”'**
  String taskMenuLabel(String title);

  /// No description provided for @viewLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get viewLists;

  /// No description provided for @listsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get listsTitle;

  /// No description provided for @listsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{open} open · {lists, plural, =0{no lists yet} =1{1 list} other{{lists} lists}}'**
  String listsSubtitle(int open, int lists);

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @myListsSection.
  ///
  /// In en, this message translates to:
  /// **'My lists'**
  String get myListsSection;

  /// No description provided for @moreSection.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreSection;

  /// No description provided for @labelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labelsTitle;

  /// No description provided for @archiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveTitle;

  /// No description provided for @newList.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get newList;

  /// No description provided for @editList.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get editList;

  /// No description provided for @createList.
  ///
  /// In en, this message translates to:
  /// **'Create list'**
  String get createList;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get nameRequired;

  /// No description provided for @colourLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour · {name}'**
  String colourLabel(String name);

  /// No description provided for @colourBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colourBlue;

  /// No description provided for @colourViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get colourViolet;

  /// No description provided for @colourMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get colourMint;

  /// No description provided for @colourAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get colourAmber;

  /// No description provided for @colourRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get colourRose;

  /// No description provided for @colourSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get colourSlate;

  /// No description provided for @insideLabel.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get insideLabel;

  /// No description provided for @insideNone.
  ///
  /// In en, this message translates to:
  /// **'No other list'**
  String get insideNone;

  /// No description provided for @favouriteLabel.
  ///
  /// In en, this message translates to:
  /// **'Show in favourites'**
  String get favouriteLabel;

  /// No description provided for @favouriteOn.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favouriteOn;

  /// No description provided for @listInside.
  ///
  /// In en, this message translates to:
  /// **'In {name} · {count, plural, =0{nothing open} other{{count} open}}'**
  String listInside(String name, int count);

  /// No description provided for @listActions.
  ///
  /// In en, this message translates to:
  /// **'List actions'**
  String get listActions;

  /// No description provided for @addToList.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}…'**
  String addToList(String name);

  /// No description provided for @emptyListTitle.
  ///
  /// In en, this message translates to:
  /// **'This list is empty'**
  String get emptyListTitle;

  /// No description provided for @emptyListBody.
  ///
  /// In en, this message translates to:
  /// **'Add a task below, or start with a section.'**
  String get emptyListBody;

  /// No description provided for @emptyInboxBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks without a list land here.'**
  String get emptyInboxBody;

  /// No description provided for @addFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addFavourite;

  /// No description provided for @removeFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavourite;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @copyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyName(String name);

  /// No description provided for @duplicated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” duplicated'**
  String duplicated(String name);

  /// No description provided for @archiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveAction;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'“{name}” archived'**
  String archived(String name);

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'“{name}” restored'**
  String restored(String name);

  /// No description provided for @archiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing archived} =1{1 list, hidden everywhere else} other{{count} lists, hidden everywhere else}}'**
  String archiveSubtitle(int count);

  /// No description provided for @emptyArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'The archive is empty'**
  String get emptyArchiveTitle;

  /// No description provided for @emptyArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'Archive a list to hide it without losing its tasks.'**
  String get emptyArchiveBody;

  /// No description provided for @taskCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String taskCount(int count);

  /// No description provided for @sectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 section} other{{count} sections}}'**
  String sectionCount(int count);

  /// No description provided for @deleteList.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get deleteList;

  /// No description provided for @deleteNamedTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteNamedTitle(String name);

  /// No description provided for @deleteListBody.
  ///
  /// In en, this message translates to:
  /// **'This also deletes what is in it: {sections}, {tasks}. To keep them, archive the list instead.'**
  String deleteListBody(String sections, String tasks);

  /// No description provided for @archiveInstead.
  ///
  /// In en, this message translates to:
  /// **'Archive instead'**
  String get archiveInstead;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @renameSection.
  ///
  /// In en, this message translates to:
  /// **'Rename section'**
  String get renameSection;

  /// No description provided for @deleteSection.
  ///
  /// In en, this message translates to:
  /// **'Delete section'**
  String get deleteSection;

  /// No description provided for @deleteSectionBody.
  ///
  /// In en, this message translates to:
  /// **'This also deletes its tasks: {tasks}.'**
  String deleteSectionBody(String tasks);

  /// No description provided for @sectionActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for “{name}”'**
  String sectionActions(String name);

  /// No description provided for @foldSection.
  ///
  /// In en, this message translates to:
  /// **'Fold “{name}”'**
  String foldSection(String name);

  /// No description provided for @unfoldSection.
  ///
  /// In en, this message translates to:
  /// **'Unfold “{name}”'**
  String unfoldSection(String name);

  /// No description provided for @deletedNamed.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted'**
  String deletedNamed(String name);

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @priorityNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get priorityNone;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @menuSetPriority.
  ///
  /// In en, this message translates to:
  /// **'Set priority'**
  String get menuSetPriority;

  /// No description provided for @menuMoveToList.
  ///
  /// In en, this message translates to:
  /// **'Move to list'**
  String get menuMoveToList;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}'**
  String movedTo(String name);

  /// No description provided for @listLabel.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listLabel;

  /// No description provided for @sectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get sectionLabel;

  /// No description provided for @noSection.
  ///
  /// In en, this message translates to:
  /// **'No section'**
  String get noSection;

  /// No description provided for @labelsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get labelsNone;

  /// No description provided for @subtasksSection.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks · {done} of {total}'**
  String subtasksSection(int done, int total);

  /// No description provided for @subtasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks'**
  String get subtasksEmpty;

  /// No description provided for @subtaskProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String subtaskProgress(int done, int total);

  /// No description provided for @addSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add sub-task'**
  String get addSubtask;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New label'**
  String get newLabel;

  /// No description provided for @renameLabel.
  ///
  /// In en, this message translates to:
  /// **'Rename label'**
  String get renameLabel;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete label'**
  String get deleteLabel;

  /// No description provided for @labelTaken.
  ///
  /// In en, this message translates to:
  /// **'This label already exists'**
  String get labelTaken;

  /// No description provided for @labelActions.
  ///
  /// In en, this message translates to:
  /// **'Label actions'**
  String get labelActions;

  /// No description provided for @findOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Find or create'**
  String get findOrCreate;

  /// No description provided for @createNamed.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String createNamed(String name);

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @labelsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No labels yet} =1{1 label} other{{count} labels}}'**
  String labelsSubtitle(int count);

  /// No description provided for @emptyLabelsTitle.
  ///
  /// In en, this message translates to:
  /// **'No labels yet'**
  String get emptyLabelsTitle;

  /// No description provided for @emptyLabelsBody.
  ///
  /// In en, this message translates to:
  /// **'Labels group tasks across lists, like “phone” or “quick”.'**
  String get emptyLabelsBody;

  /// No description provided for @emptyLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing open here'**
  String get emptyLabelTitle;

  /// No description provided for @emptyLabelBody.
  ///
  /// In en, this message translates to:
  /// **'Open tasks with this label show up here.'**
  String get emptyLabelBody;

  /// No description provided for @addWithLabel.
  ///
  /// In en, this message translates to:
  /// **'Add with label {name}…'**
  String addWithLabel(String name);

  /// No description provided for @labelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} open in {lists, plural, =1{1 list} other{{lists} lists}}'**
  String labelSubtitle(int count, int lists);

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @timePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a time…'**
  String get timePick;

  /// No description provided for @timeNone.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get timeNone;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @durationNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get durationNone;

  /// No description provided for @deadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadlineLabel;

  /// No description provided for @deadlineNone.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get deadlineNone;

  /// No description provided for @deadlineBy.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {day}'**
  String deadlineBy(String day);

  /// No description provided for @repeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatLabel;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get repeatNone;

  /// No description provided for @repeatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get repeatCustom;

  /// No description provided for @repeatEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatEveryDay;

  /// No description provided for @repeatDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Every {count} days}}'**
  String repeatDays(int count);

  /// No description provided for @repeatEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatEveryWeek;

  /// No description provided for @repeatWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Every {count} weeks}}'**
  String repeatWeeks(int count);

  /// No description provided for @repeatEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatEveryMonth;

  /// No description provided for @repeatMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Every {count} months}}'**
  String repeatMonths(int count);

  /// No description provided for @repeatEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatEveryYear;

  /// No description provided for @repeatYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Every {count} years}}'**
  String repeatYears(int count);

  /// No description provided for @repeatWorkdays.
  ///
  /// In en, this message translates to:
  /// **'Monday to Friday'**
  String get repeatWorkdays;

  /// No description provided for @repeatFromDone.
  ///
  /// In en, this message translates to:
  /// **'{rule}, after completion'**
  String repeatFromDone(String rule);

  /// No description provided for @repeatFromDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Count from completion'**
  String get repeatFromDoneLabel;

  /// No description provided for @repeatLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get repeatLess;

  /// No description provided for @repeatMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get repeatMore;

  /// No description provided for @repeatNext.
  ///
  /// In en, this message translates to:
  /// **'“{title}” done. Next: {day}'**
  String repeatNext(String title, String day);

  /// No description provided for @unitDay.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get unitDay;

  /// No description provided for @unitWeek.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get unitWeek;

  /// No description provided for @unitMonth.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get unitMonth;

  /// No description provided for @unitYear.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get unitYear;

  /// No description provided for @lengthMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String lengthMinutes(int count);

  /// No description provided for @lengthHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String lengthHours(int count);

  /// No description provided for @lengthDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String lengthDays(int count);

  /// No description provided for @remindersLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersLabel;

  /// No description provided for @remindersNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get remindersNone;

  /// No description provided for @reminderAtTime.
  ///
  /// In en, this message translates to:
  /// **'At the set time'**
  String get reminderAtTime;

  /// No description provided for @reminderBefore.
  ///
  /// In en, this message translates to:
  /// **'{length} before'**
  String reminderBefore(String length);

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app. You can turn them on in the phone’s settings.'**
  String get remindersOff;

  /// No description provided for @autoReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind at the set time'**
  String get autoReminder;

  /// No description provided for @keepAsTyped.
  ///
  /// In en, this message translates to:
  /// **'Keep as text'**
  String get keepAsTyped;

  /// No description provided for @readText.
  ///
  /// In en, this message translates to:
  /// **'Read dates'**
  String get readText;

  /// No description provided for @quickAddExample.
  ///
  /// In en, this message translates to:
  /// **'For example “Call Anna tomorrow at 9 #Work”'**
  String get quickAddExample;

  /// No description provided for @viewOptions.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewOptions;

  /// No description provided for @layoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layoutLabel;

  /// No description provided for @layoutList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get layoutList;

  /// No description provided for @layoutBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get layoutBoard;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortLabel;

  /// No description provided for @sortManual.
  ///
  /// In en, this message translates to:
  /// **'My order'**
  String get sortManual;

  /// No description provided for @sortDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortDate;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortCreated.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortCreated;

  /// No description provided for @groupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get groupLabel;

  /// No description provided for @groupNone.
  ///
  /// In en, this message translates to:
  /// **'No groups'**
  String get groupNone;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get noLabel;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get anyDate;

  /// No description provided for @next7Days.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get next7Days;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search titles and notes'**
  String get searchLabel;

  /// No description provided for @searchHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Find any task'**
  String get searchHintTitle;

  /// No description provided for @searchHintBody.
  ///
  /// In en, this message translates to:
  /// **'Type a word, or narrow it down with the chips above.'**
  String get searchHintBody;

  /// No description provided for @nothingFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFoundTitle;

  /// No description provided for @nothingFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Try fewer words or fewer chips.'**
  String get nothingFoundBody;

  /// No description provided for @clearText.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get clearText;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @filtersSection.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersSection;

  /// No description provided for @saveFilter.
  ///
  /// In en, this message translates to:
  /// **'Save as filter'**
  String get saveFilter;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @filterSaved.
  ///
  /// In en, this message translates to:
  /// **'Filter “{name}” saved'**
  String filterSaved(String name);

  /// No description provided for @filterActions.
  ///
  /// In en, this message translates to:
  /// **'Filter actions'**
  String get filterActions;

  /// No description provided for @renameFilter.
  ///
  /// In en, this message translates to:
  /// **'Rename filter'**
  String get renameFilter;

  /// No description provided for @deleteFilter.
  ///
  /// In en, this message translates to:
  /// **'Delete filter'**
  String get deleteFilter;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day.'**
  String get calendarEmpty;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @selectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAction;

  /// No description provided for @selectNamed.
  ///
  /// In en, this message translates to:
  /// **'Select “{title}”'**
  String selectNamed(String title);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @endSelection.
  ///
  /// In en, this message translates to:
  /// **'End selection'**
  String get endSelection;

  /// No description provided for @addLabels.
  ///
  /// In en, this message translates to:
  /// **'Add labels'**
  String get addLabels;

  /// No description provided for @tasksChanged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task changed} other{{count} tasks changed}}'**
  String tasksChanged(int count);

  /// No description provided for @accentLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get accentLabel;

  /// No description provided for @accentDefault.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get accentDefault;

  /// No description provided for @colourTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colourTeal;

  /// No description provided for @swipesSection.
  ///
  /// In en, this message translates to:
  /// **'Swipes'**
  String get swipesSection;

  /// No description provided for @swipeRightLabel.
  ///
  /// In en, this message translates to:
  /// **'Swipe right'**
  String get swipeRightLabel;

  /// No description provided for @swipeLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Swipe left'**
  String get swipeLeftLabel;

  /// No description provided for @swipeNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get swipeNothing;

  /// No description provided for @backupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backupsLabel;

  /// No description provided for @backupsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily, on this phone'**
  String get backupsDaily;

  /// No description provided for @noBackups.
  ///
  /// In en, this message translates to:
  /// **'There are no backups yet.'**
  String get noBackups;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Nothing was replaced, because your current tasks could not be backed up first.'**
  String get backupFailed;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'{count} done today'**
  String doneToday(int count);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Reach your goal to start a streak} =1{1 day in a row} other{{count} days in a row}}'**
  String streakDays(int count);

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get goalLabel;

  /// No description provided for @goalOff.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get goalOff;

  /// No description provided for @goalLine.
  ///
  /// In en, this message translates to:
  /// **'Line: goal of {count} a day'**
  String goalLine(int count);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearHistory;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing completed yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks appear here, even after you delete them.'**
  String get historyEmptyBody;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments and files'**
  String get commentsTitle;

  /// No description provided for @commentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentLabel;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get addComment;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get attachFile;

  /// No description provided for @attachFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be attached.'**
  String get attachFailed;

  /// No description provided for @fileMissing.
  ///
  /// In en, this message translates to:
  /// **'This file is not on this phone.'**
  String get fileMissing;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// No description provided for @commentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted'**
  String get commentDeleted;

  /// No description provided for @templatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templatesTitle;

  /// No description provided for @templatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap one to make a new list from it.'**
  String get templatesSubtitle;

  /// No description provided for @ownTemplates.
  ///
  /// In en, this message translates to:
  /// **'Your templates'**
  String get ownTemplates;

  /// No description provided for @builtInTemplates.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get builtInTemplates;

  /// No description provided for @saveAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as template'**
  String get saveAsTemplate;

  /// No description provided for @templateSaved.
  ///
  /// In en, this message translates to:
  /// **'Template “{name}” saved'**
  String templateSaved(String name);

  /// No description provided for @deleteTemplate.
  ///
  /// In en, this message translates to:
  /// **'Delete template “{name}”'**
  String deleteTemplate(String name);

  /// No description provided for @templateTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get templateTrip;

  /// No description provided for @templateTripTasks.
  ///
  /// In en, this message translates to:
  /// **'# Before\n- Book the journey\n- Book a place to stay\n- Check passport and papers\n# Pack\n- Clothes\n- Chargers\n- Medicine\n# Last day\n- Empty the fridge\n- Turn off lights and heating'**
  String get templateTripTasks;

  /// No description provided for @templateEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get templateEvent;

  /// No description provided for @templateEventTasks.
  ///
  /// In en, this message translates to:
  /// **'# Plan\n- Choose a date\n- Write the guest list\n- Send invitations\n# Place and food\n- Find a place\n- Order food and drinks\n# On the day\n- Set up the room\n- Welcome the guests'**
  String get templateEventTasks;

  /// No description provided for @templateReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get templateReview;

  /// No description provided for @templateReviewTasks.
  ///
  /// In en, this message translates to:
  /// **'- Empty the Inbox\n- Look at what is overdue\n- Check the next seven days\n- Choose three goals for the week'**
  String get templateReviewTasks;

  /// No description provided for @widgetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing left for today'**
  String get widgetEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
