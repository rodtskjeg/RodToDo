// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'RodToDo';

  @override
  String get allTasksTitle => 'Все задачи';

  @override
  String headerSubtitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открыто',
      many: '$count открыто',
      few: '$count открыты',
      one: '$count открыта',
      zero: 'нет открытых',
    );
    return '$date · $_temp0';
  }

  @override
  String progressLabel(int done, int total) {
    return 'Выполнено $done из $total';
  }

  @override
  String completedSection(int count) {
    return 'Выполнено · $count';
  }

  @override
  String get addTaskPlaceholder => 'Добавить задачу…';

  @override
  String get newTaskTitle => 'Новая задача';

  @override
  String get taskFieldLabel => 'Задача';

  @override
  String get addTaskAction => 'Добавить задачу';

  @override
  String get quickAddHint => 'Enter тоже сохраняет.';

  @override
  String get emptyTitle => 'Пока пусто';

  @override
  String get emptyBody =>
      'Добавьте задачу ниже. Она хранится только на этом устройстве.';

  @override
  String get swipeComplete => 'Готово';

  @override
  String get swipeReopen => 'Вернуть';

  @override
  String get swipeDelete => 'Удалить';

  @override
  String taskDeleted(String title) {
    return '«$title» удалена';
  }

  @override
  String taskCompleted(String title) {
    return '«$title» выполнена';
  }

  @override
  String get undo => 'Отменить';

  @override
  String get saveFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get loadErrorTitle => 'Не удалось открыть задачи';

  @override
  String get loadErrorBody =>
      'RodToDo не может прочитать хранилище на этом устройстве. Ваши задачи не удалены.';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get copyErrorDetails => 'Скопировать детали ошибки';

  @override
  String get errorCopied => 'Детали ошибки скопированы';

  @override
  String overdueLabel(String when) {
    return 'Просрочено · $when';
  }

  @override
  String get dueToday => 'Сегодня';

  @override
  String get dueTomorrow => 'Завтра';

  @override
  String get dueYesterday => 'Вчера';

  @override
  String get highPriority => 'Важно';

  @override
  String markDone(String title) {
    return 'Отметить «$title» как выполненную';
  }

  @override
  String markOpen(String title) {
    return 'Отметить «$title» как невыполненную';
  }
}
