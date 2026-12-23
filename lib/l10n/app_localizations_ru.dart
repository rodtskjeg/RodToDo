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

  @override
  String get viewToday => 'Сегодня';

  @override
  String get viewUpcoming => 'Скоро';

  @override
  String get viewAll => 'Все';

  @override
  String get todayTitle => 'Сегодня';

  @override
  String get upcomingTitle => 'Скоро';

  @override
  String upcomingSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи запланировано',
      many: '$count задач запланировано',
      few: '$count задачи запланированы',
      one: '$count задача запланирована',
      zero: 'Ничего не запланировано',
    );
    return '$_temp0';
  }

  @override
  String allSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открыто',
      many: '$count открыто',
      few: '$count открыты',
      one: '$count открыта',
      zero: 'Нет открытых',
    );
    return '$_temp0';
  }

  @override
  String get emptyTodayTitle => 'На сегодня ничего';

  @override
  String get emptyTodayBody => 'Добавьте задачу ниже или отдохните.';

  @override
  String get emptyUpcomingTitle => 'Ничего не запланировано';

  @override
  String get emptyUpcomingBody => 'Здесь появятся задачи с будущей датой.';

  @override
  String get clearCompleted => 'Очистить';

  @override
  String completedCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count выполненных задачи',
      many: 'Удалено $count выполненных задач',
      few: 'Удалены $count выполненные задачи',
      one: 'Удалена $count выполненная задача',
    );
    return '$_temp0';
  }

  @override
  String get chipDate => 'Дата';

  @override
  String get chipPriority => 'Важность';

  @override
  String get dateNone => 'Без даты';

  @override
  String get dateNextWeek => 'Через неделю';

  @override
  String get datePick => 'Выбрать дату…';

  @override
  String get menuEdit => 'Изменить';

  @override
  String get menuSetDue => 'Установить срок';

  @override
  String get menuMoveUp => 'Переместить вверх';

  @override
  String get menuMoveDown => 'Переместить вниз';

  @override
  String get editTaskTitle => 'Изменить задачу';

  @override
  String get titleLabel => 'Название';

  @override
  String get noteLabel => 'Заметка';

  @override
  String get notePlaceholder => 'Добавить заметку';

  @override
  String get dueDateLabel => 'Срок';

  @override
  String get priorityLabel => 'Важность';

  @override
  String get priorityNormal => 'Обычная';

  @override
  String get markAsDone => 'Отметить выполненной';

  @override
  String get markAsOpen => 'Вернуть в работу';

  @override
  String createdNote(String date) {
    return 'Создано $date · изменения сохраняются автоматически';
  }

  @override
  String get titleRequired => 'Введите название задачи';

  @override
  String get deleteTask => 'Удалить задачу';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsTooltip => 'Настройки';

  @override
  String get appearanceSection => 'Оформление';

  @override
  String get themeLabel => 'Тема';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get languageLabel => 'Язык';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get dataSection => 'Ваши данные';

  @override
  String get exportLabel => 'Экспорт задач';

  @override
  String get importLabel => 'Импорт задач';

  @override
  String get jsonFile => 'Файл JSON';

  @override
  String get aboutSection => 'О приложении';

  @override
  String get versionLabel => 'Версия';

  @override
  String get licensesLabel => 'Лицензии';

  @override
  String get privacyNote =>
      'RodToDo хранит задачи только на этом устройстве. Без аккаунта и без слежки.';

  @override
  String get importConfirmTitle => 'Заменить задачи?';

  @override
  String importConfirmBody(int current, int count) {
    return 'Ваши задачи ($current) будут заменены задачами из файла ($count).';
  }

  @override
  String get replace => 'Заменить';

  @override
  String get cancel => 'Отмена';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count задачи',
      many: 'Импортировано $count задач',
      few: 'Импортированы $count задачи',
      one: 'Импортирована $count задача',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'Этот файл не является экспортом RodToDo.';

  @override
  String get exportSubject => 'Задачи RodToDo';

  @override
  String taskMenuLabel(String title) {
    return 'Действия для «$title»';
  }
}
