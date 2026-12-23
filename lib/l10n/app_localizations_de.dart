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
}
