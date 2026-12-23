// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'RodToDo';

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
  String get quickAddHint => 'Mit Enter wird ebenfalls gespeichert.';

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
  String get loadErrorBody =>
      'RodToDo konnte den Speicher auf diesem Gerät nicht lesen. Deine Aufgaben wurden nicht gelöscht.';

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
  String get viewAll => 'Alle';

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
  String get priorityNormal => 'Normal';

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
  String get privacyNote =>
      'RodToDo speichert deine Aufgaben nur auf diesem Gerät. Kein Konto, kein Tracking.';

  @override
  String get importConfirmTitle => 'Aufgaben ersetzen?';

  @override
  String importConfirmBody(int current, int count) {
    return 'Damit werden deine $current Aufgaben durch $count Aufgaben aus der Datei ersetzt.';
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
  String get importFailed => 'Diese Datei ist kein RodToDo-Export.';

  @override
  String get exportSubject => 'RodToDo-Aufgaben';

  @override
  String taskMenuLabel(String title) {
    return 'Aktionen für „$title“';
  }
}
