// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get allTasksTitle => 'Alle Aufgaben';

  @override
  String headerSubtitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offen',
      one: '1 offen',
      zero: 'nichts offen',
    );
    return '$date · $_temp0';
  }

  @override
  String progressLabel(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String completedSection(int count) {
    return 'Erledigt · $count';
  }

  @override
  String get addTaskPlaceholder => 'Aufgabe hinzufügen…';

  @override
  String get newTaskTitle => 'Neue Aufgabe';

  @override
  String get taskFieldLabel => 'Aufgabe';

  @override
  String get addTaskAction => 'Aufgabe hinzufügen';

  @override
  String get emptyTitle => 'Noch nichts da';

  @override
  String get emptyBody =>
      'Füge unten eine Aufgabe hinzu. Sie bleibt auf diesem Gerät.';

  @override
  String get swipeComplete => 'Erledigt';

  @override
  String get swipeReopen => 'Wieder öffnen';

  @override
  String get swipeDelete => 'Löschen';

  @override
  String taskDeleted(String title) {
    return '„$title“ gelöscht';
  }

  @override
  String taskCompleted(String title) {
    return '„$title“ erledigt';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get saveFailed =>
      'Speichern fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get loadErrorTitle => 'Aufgaben konnten nicht geöffnet werden';

  @override
  String loadErrorBody(String app) {
    return '$app konnte den Speicher auf diesem Gerät nicht lesen. Deine Aufgaben wurden nicht gelöscht.';
  }

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get copyErrorDetails => 'Fehlerdetails kopieren';

  @override
  String get errorCopied => 'Fehlerdetails kopiert';

  @override
  String overdueLabel(String when) {
    return 'Überfällig · $when';
  }

  @override
  String get dueToday => 'Heute';

  @override
  String get dueTomorrow => 'Morgen';

  @override
  String get dueYesterday => 'Gestern';

  @override
  String get highPriority => 'Hoch';

  @override
  String markDone(String title) {
    return '„$title“ als erledigt markieren';
  }

  @override
  String markOpen(String title) {
    return '„$title“ als offen markieren';
  }

  @override
  String get viewToday => 'Heute';

  @override
  String get viewUpcoming => 'Demnächst';

  @override
  String get todayTitle => 'Heute';

  @override
  String get upcomingTitle => 'Demnächst';

  @override
  String upcomingSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben geplant',
      one: '1 Aufgabe geplant',
      zero: 'Nichts geplant',
    );
    return '$_temp0';
  }

  @override
  String allSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offen',
      one: '1 offen',
      zero: 'Nichts offen',
    );
    return '$_temp0';
  }

  @override
  String get emptyTodayTitle => 'Heute ist nichts fällig';

  @override
  String get emptyTodayBody =>
      'Füge unten eine Aufgabe hinzu oder genieße die freie Zeit.';

  @override
  String get emptyUpcomingTitle => 'Nichts geplant';

  @override
  String get emptyUpcomingBody =>
      'Aufgaben mit einem künftigen Datum erscheinen hier.';

  @override
  String get clearCompleted => 'Leeren';

  @override
  String completedCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erledigte Aufgaben entfernt',
      one: '1 erledigte Aufgabe entfernt',
    );
    return '$_temp0';
  }

  @override
  String get chipDate => 'Datum';

  @override
  String get chipPriority => 'Priorität';

  @override
  String get dateNone => 'Kein Datum';

  @override
  String get dateNextWeek => 'Nächste Woche';

  @override
  String get datePick => 'Datum wählen…';

  @override
  String get menuEdit => 'Bearbeiten';

  @override
  String get menuSetDue => 'Fälligkeit setzen';

  @override
  String get menuMoveUp => 'Nach oben';

  @override
  String get menuMoveDown => 'Nach unten';

  @override
  String get editTaskTitle => 'Aufgabe bearbeiten';

  @override
  String get titleLabel => 'Titel';

  @override
  String get noteLabel => 'Notiz';

  @override
  String get notePlaceholder => 'Notiz hinzufügen';

  @override
  String get dueDateLabel => 'Fällig am';

  @override
  String get priorityLabel => 'Priorität';

  @override
  String get markAsDone => 'Als erledigt markieren';

  @override
  String get markAsOpen => 'Als offen markieren';

  @override
  String createdNote(String date) {
    return 'Erstellt am $date · Änderungen werden automatisch gespeichert';
  }

  @override
  String get titleRequired => 'Gib der Aufgabe einen Titel';

  @override
  String get deleteTask => 'Aufgabe löschen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsTooltip => 'Einstellungen';

  @override
  String get appearanceSection => 'Darstellung';

  @override
  String get themeLabel => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get dataSection => 'Deine Daten';

  @override
  String get exportLabel => 'Aufgaben exportieren';

  @override
  String get importLabel => 'Aufgaben importieren';

  @override
  String get jsonFile => 'JSON-Datei';

  @override
  String get aboutSection => 'Über';

  @override
  String get versionLabel => 'Version';

  @override
  String get licensesLabel => 'Lizenzen';

  @override
  String privacyNote(String app) {
    return '$app speichert deine Aufgaben nur auf diesem Gerät. Kein Konto, kein Tracking.';
  }

  @override
  String get importConfirmTitle => 'Aufgaben ersetzen?';

  @override
  String importConfirmBody(int current, int count) {
    return 'Deine $current Aufgaben und alle Listen werden durch $count Aufgaben aus der Datei ersetzt.';
  }

  @override
  String get replace => 'Ersetzen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben importiert',
      one: '1 Aufgabe importiert',
    );
    return '$_temp0';
  }

  @override
  String importFailed(String app) {
    return 'Diese Datei ist kein $app-Export.';
  }

  @override
  String exportSubject(String app) {
    return '$app-Aufgaben';
  }

  @override
  String taskMenuLabel(String title) {
    return 'Aktionen für „$title“';
  }

  @override
  String get viewLists => 'Listen';

  @override
  String get listsTitle => 'Listen';

  @override
  String listsSubtitle(int open, int lists) {
    String _temp0 = intl.Intl.pluralLogic(
      lists,
      locale: localeName,
      other: '$lists Listen',
      one: '1 Liste',
      zero: 'noch keine Listen',
    );
    return '$open offen · $_temp0';
  }

  @override
  String get inbox => 'Eingang';

  @override
  String get myListsSection => 'Meine Listen';

  @override
  String get moreSection => 'Mehr';

  @override
  String get labelsTitle => 'Labels';

  @override
  String get archiveTitle => 'Archiv';

  @override
  String get newList => 'Neue Liste';

  @override
  String get editList => 'Liste bearbeiten';

  @override
  String get createList => 'Liste erstellen';

  @override
  String get saveAction => 'Speichern';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Gib einen Namen ein';

  @override
  String colourLabel(String name) {
    return 'Farbe · $name';
  }

  @override
  String get colourBlue => 'Blau';

  @override
  String get colourViolet => 'Violett';

  @override
  String get colourMint => 'Mint';

  @override
  String get colourAmber => 'Bernstein';

  @override
  String get colourRose => 'Rosé';

  @override
  String get colourSlate => 'Schiefer';

  @override
  String get insideLabel => 'Innerhalb von';

  @override
  String get insideNone => 'Keiner anderen Liste';

  @override
  String get favouriteLabel => 'Als Favorit zeigen';

  @override
  String get favouriteOn => 'Favorit';

  @override
  String listInside(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offen',
      zero: 'nichts offen',
    );
    return 'In $name · $_temp0';
  }

  @override
  String get listActions => 'Listenaktionen';

  @override
  String addToList(String name) {
    return 'Zu $name hinzufügen…';
  }

  @override
  String get emptyListTitle => 'Diese Liste ist leer';

  @override
  String get emptyListBody =>
      'Füge unten eine Aufgabe hinzu oder beginne mit einem Abschnitt.';

  @override
  String get emptyInboxBody => 'Aufgaben ohne Liste landen hier.';

  @override
  String get addFavourite => 'Zu Favoriten';

  @override
  String get removeFavourite => 'Aus Favoriten entfernen';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String copyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String duplicated(String name) {
    return '„$name“ dupliziert';
  }

  @override
  String get archiveAction => 'Archivieren';

  @override
  String archived(String name) {
    return '„$name“ archiviert';
  }

  @override
  String get restoreAction => 'Wiederherstellen';

  @override
  String restored(String name) {
    return '„$name“ wiederhergestellt';
  }

  @override
  String archiveSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Listen, sonst überall ausgeblendet',
      one: '1 Liste, sonst überall ausgeblendet',
      zero: 'Nichts archiviert',
    );
    return '$_temp0';
  }

  @override
  String get emptyArchiveTitle => 'Das Archiv ist leer';

  @override
  String get emptyArchiveBody =>
      'Archiviere eine Liste, um sie auszublenden, ohne Aufgaben zu verlieren.';

  @override
  String taskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String sectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschnitte',
      one: '1 Abschnitt',
    );
    return '$_temp0';
  }

  @override
  String get deleteList => 'Liste löschen';

  @override
  String deleteNamedTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String deleteListBody(String sections, String tasks) {
    return 'Der Inhalt wird mitgelöscht: $sections, $tasks. Archiviere die Liste, um alles zu behalten.';
  }

  @override
  String get archiveInstead => 'Stattdessen archivieren';

  @override
  String get addSection => 'Abschnitt hinzufügen';

  @override
  String get renameSection => 'Abschnitt umbenennen';

  @override
  String get deleteSection => 'Abschnitt löschen';

  @override
  String deleteSectionBody(String tasks) {
    return 'Die Aufgaben darin werden mitgelöscht: $tasks.';
  }

  @override
  String sectionActions(String name) {
    return 'Aktionen für „$name“';
  }

  @override
  String foldSection(String name) {
    return '„$name“ einklappen';
  }

  @override
  String unfoldSection(String name) {
    return '„$name“ ausklappen';
  }

  @override
  String deletedNamed(String name) {
    return '„$name“ gelöscht';
  }

  @override
  String get deleteAction => 'Löschen';

  @override
  String get priorityNone => 'Keine';

  @override
  String get priorityLow => 'Niedrig';

  @override
  String get priorityMedium => 'Mittel';

  @override
  String get menuSetPriority => 'Priorität setzen';

  @override
  String get menuMoveToList => 'In Liste verschieben';

  @override
  String movedTo(String name) {
    return 'Nach $name verschoben';
  }

  @override
  String get listLabel => 'Liste';

  @override
  String get sectionLabel => 'Abschnitt';

  @override
  String get noSection => 'Kein Abschnitt';

  @override
  String get labelsNone => 'Keine';

  @override
  String subtasksSection(int done, int total) {
    return 'Unteraufgaben · $done von $total';
  }

  @override
  String get subtasksEmpty => 'Unteraufgaben';

  @override
  String subtaskProgress(int done, int total) {
    return '$done von $total';
  }

  @override
  String get addSubtask => 'Unteraufgabe hinzufügen';

  @override
  String get newLabel => 'Neues Label';

  @override
  String get renameLabel => 'Label umbenennen';

  @override
  String get deleteLabel => 'Label löschen';

  @override
  String get labelTaken => 'Dieses Label gibt es schon';

  @override
  String get labelActions => 'Labelaktionen';

  @override
  String get findOrCreate => 'Suchen oder erstellen';

  @override
  String createNamed(String name) {
    return '„$name“ erstellen';
  }

  @override
  String get doneAction => 'Fertig';

  @override
  String labelsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Labels',
      one: '1 Label',
      zero: 'Noch keine Labels',
    );
    return '$_temp0';
  }

  @override
  String get emptyLabelsTitle => 'Noch keine Labels';

  @override
  String get emptyLabelsBody =>
      'Labels verbinden Aufgaben über Listen hinweg, etwa „Telefon“ oder „kurz“.';

  @override
  String get emptyLabelTitle => 'Hier ist nichts offen';

  @override
  String get emptyLabelBody =>
      'Offene Aufgaben mit diesem Label erscheinen hier.';

  @override
  String addWithLabel(String name) {
    return 'Mit Label $name hinzufügen…';
  }

  @override
  String labelSubtitle(int count, int lists) {
    String _temp0 = intl.Intl.pluralLogic(
      lists,
      locale: localeName,
      other: '$lists Listen',
      one: '1 Liste',
    );
    return '$count offen in $_temp0';
  }

  @override
  String get timeLabel => 'Uhrzeit';

  @override
  String get timePick => 'Uhrzeit wählen…';

  @override
  String get timeNone => 'Keine Uhrzeit';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get durationNone => 'Nicht festgelegt';

  @override
  String get deadlineLabel => 'Frist';

  @override
  String get deadlineNone => 'Keine Frist';

  @override
  String deadlineBy(String day) {
    return 'Frist: $day';
  }

  @override
  String get repeatLabel => 'Wiederholen';

  @override
  String get repeatNone => 'Keine Wiederholung';

  @override
  String get repeatCustom => 'Eigene Regel…';

  @override
  String get repeatEveryDay => 'Jeden Tag';

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Tage',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryWeek => 'Jede Woche';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Wochen',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryMonth => 'Jeden Monat';

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Monate',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryYear => 'Jedes Jahr';

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Jahre',
    );
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'Montag bis Freitag';

  @override
  String repeatFromDone(String rule) {
    return '$rule, nach Erledigung';
  }

  @override
  String get repeatFromDoneLabel => 'Ab Erledigung zählen';

  @override
  String get repeatLess => 'Weniger';

  @override
  String get repeatMore => 'Mehr';

  @override
  String repeatNext(String title, String day) {
    return '„$title“ erledigt. Nächstes Mal: $day';
  }

  @override
  String get unitDay => 'Tage';

  @override
  String get unitWeek => 'Wochen';

  @override
  String get unitMonth => 'Monate';

  @override
  String get unitYear => 'Jahre';

  @override
  String lengthMinutes(int count) {
    return '$count Min.';
  }

  @override
  String lengthHours(int count) {
    return '$count Std.';
  }

  @override
  String lengthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get remindersLabel => 'Erinnerungen';

  @override
  String get remindersNone => 'Keine';

  @override
  String get reminderAtTime => 'Zur Uhrzeit';

  @override
  String reminderBefore(String length) {
    return '$length vorher';
  }

  @override
  String get remindersOff =>
      'Mitteilungen sind für diese App ausgeschaltet. Du kannst sie in den Einstellungen des Telefons einschalten.';

  @override
  String get autoReminder => 'Zur Uhrzeit erinnern';

  @override
  String get keepAsTyped => 'Als Text lassen';

  @override
  String get readText => 'Daten erkennen';

  @override
  String get quickAddExample =>
      'Zum Beispiel „Anna anrufen morgen um 9 #Arbeit“';

  @override
  String get viewOptions => 'Ansicht';

  @override
  String get layoutLabel => 'Darstellung';

  @override
  String get layoutList => 'Liste';

  @override
  String get layoutBoard => 'Board';

  @override
  String get sortLabel => 'Sortieren nach';

  @override
  String get sortManual => 'Eigene Reihenfolge';

  @override
  String get sortDate => 'Datum';

  @override
  String get sortName => 'Name';

  @override
  String get sortCreated => 'Neueste zuerst';

  @override
  String get groupLabel => 'Gruppieren nach';

  @override
  String get groupNone => 'Keine Gruppen';

  @override
  String get overdue => 'Überfällig';

  @override
  String get noDate => 'Kein Datum';

  @override
  String get noLabel => 'Kein Label';

  @override
  String get anyDate => 'Beliebiges Datum';

  @override
  String get next7Days => 'Nächste 7 Tage';

  @override
  String get searchTitle => 'Suche';

  @override
  String get searchLabel => 'Titel und Notizen durchsuchen';

  @override
  String get searchHintTitle => 'Jede Aufgabe finden';

  @override
  String get searchHintBody =>
      'Gib ein Wort ein oder grenze die Suche mit den Chips oben ein.';

  @override
  String get nothingFoundTitle => 'Nichts gefunden';

  @override
  String get nothingFoundBody =>
      'Versuche es mit weniger Wörtern oder weniger Chips.';

  @override
  String get clearText => 'Text löschen';

  @override
  String get completedLabel => 'Erledigt';

  @override
  String get filtersSection => 'Filter';

  @override
  String get saveFilter => 'Als Filter speichern';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String filterSaved(String name) {
    return 'Filter „$name“ gespeichert';
  }

  @override
  String get filterActions => 'Filteraktionen';

  @override
  String get renameFilter => 'Filter umbenennen';

  @override
  String get deleteFilter => 'Filter löschen';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get calendarEmpty => 'Für diesen Tag ist nichts geplant.';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get selectAction => 'Auswählen';

  @override
  String selectNamed(String title) {
    return '„$title“ auswählen';
  }

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get endSelection => 'Auswahl beenden';

  @override
  String get addLabels => 'Labels hinzufügen';

  @override
  String tasksChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben geändert',
      one: '1 Aufgabe geändert',
    );
    return '$_temp0';
  }

  @override
  String get accentLabel => 'Farbe';

  @override
  String get accentDefault => 'Standard';

  @override
  String get colourTeal => 'Petrol';

  @override
  String get swipesSection => 'Wischgesten';

  @override
  String get swipeRightLabel => 'Nach rechts';

  @override
  String get swipeLeftLabel => 'Nach links';

  @override
  String get swipeNothing => 'Nichts';

  @override
  String get backupsLabel => 'Sicherungen';

  @override
  String get backupsDaily => 'Täglich, auf diesem Telefon';

  @override
  String get noBackups => 'Es gibt noch keine Sicherungen.';

  @override
  String get backupFailed =>
      'Nichts wurde ersetzt, weil deine aktuellen Aufgaben vorher nicht gesichert werden konnten.';

  @override
  String get progressTitle => 'Fortschritt';

  @override
  String doneToday(int count) {
    return '$count heute erledigt';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
      zero: 'Erreiche dein Ziel, um eine Serie zu starten',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Letzte 7 Tage';

  @override
  String get goalLabel => 'Tagesziel';

  @override
  String get goalOff => 'Kein Ziel';

  @override
  String goalLine(int count) {
    return 'Linie: Ziel von $count pro Tag';
  }

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get clearHistory => 'Leeren';

  @override
  String get historyCleared => 'Verlauf geleert';

  @override
  String get historyEmptyTitle => 'Noch nichts erledigt';

  @override
  String get historyEmptyBody =>
      'Erledigte Aufgaben erscheinen hier, auch wenn du sie später löschst.';

  @override
  String get commentsTitle => 'Kommentare und Dateien';

  @override
  String get commentLabel => 'Kommentar';

  @override
  String get addComment => 'Kommentar hinzufügen';

  @override
  String get attachFile => 'Datei anhängen';

  @override
  String get attachFailed => 'Die Datei konnte nicht angehängt werden.';

  @override
  String get fileMissing => 'Diese Datei ist nicht auf diesem Telefon.';

  @override
  String get deleteComment => 'Kommentar löschen';

  @override
  String get commentDeleted => 'Kommentar gelöscht';

  @override
  String get templatesTitle => 'Vorlagen';

  @override
  String get templatesSubtitle =>
      'Tippe auf eine, um daraus eine neue Liste zu machen.';

  @override
  String get ownTemplates => 'Deine Vorlagen';

  @override
  String get builtInTemplates => 'Fertige Vorlagen';

  @override
  String get saveAsTemplate => 'Als Vorlage speichern';

  @override
  String templateSaved(String name) {
    return 'Vorlage „$name“ gespeichert';
  }

  @override
  String deleteTemplate(String name) {
    return 'Vorlage „$name“ löschen';
  }

  @override
  String get templateTrip => 'Reise';

  @override
  String get templateTripTasks =>
      '# Vorher\n- Fahrt buchen\n- Unterkunft buchen\n- Ausweis und Papiere prüfen\n# Packen\n- Kleidung\n- Ladegeräte\n- Medikamente\n# Letzter Tag\n- Kühlschrank leeren\n- Licht und Heizung ausschalten';

  @override
  String get templateEvent => 'Feier';

  @override
  String get templateEventTasks =>
      '# Planen\n- Termin festlegen\n- Gästeliste schreiben\n- Einladungen verschicken\n# Ort und Essen\n- Ort finden\n- Essen und Getränke bestellen\n# Am Tag selbst\n- Raum vorbereiten\n- Gäste begrüßen';

  @override
  String get templateReview => 'Wochenrückblick';

  @override
  String get templateReviewTasks =>
      '- Eingang leeren\n- Überfälliges ansehen\n- Die nächsten sieben Tage prüfen\n- Drei Ziele für die Woche wählen';

  @override
  String get widgetEmpty => 'Für heute ist alles erledigt';
}
