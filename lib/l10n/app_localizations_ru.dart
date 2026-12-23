// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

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
  String loadErrorBody(String app) {
    return '$app не может прочитать хранилище на этом устройстве. Ваши задачи не удалены.';
  }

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
  String privacyNote(String app) {
    return '$app хранит задачи только на этом устройстве. Без аккаунта и без слежки.';
  }

  @override
  String get importConfirmTitle => 'Заменить задачи?';

  @override
  String importConfirmBody(int current, int count) {
    return 'Ваши задачи ($current) и все списки будут заменены задачами из файла ($count).';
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
  String importFailed(String app) {
    return 'Этот файл не является экспортом $app.';
  }

  @override
  String exportSubject(String app) {
    return 'Задачи $app';
  }

  @override
  String taskMenuLabel(String title) {
    return 'Действия для «$title»';
  }

  @override
  String get viewLists => 'Списки';

  @override
  String get listsTitle => 'Списки';

  @override
  String listsSubtitle(int open, int lists) {
    String _temp0 = intl.Intl.pluralLogic(
      lists,
      locale: localeName,
      other: '$lists списка',
      many: '$lists списков',
      few: '$lists списка',
      one: '$lists список',
      zero: 'списков пока нет',
    );
    return 'Открыто: $open · $_temp0';
  }

  @override
  String get inbox => 'Входящие';

  @override
  String get myListsSection => 'Мои списки';

  @override
  String get moreSection => 'Ещё';

  @override
  String get labelsTitle => 'Метки';

  @override
  String get archiveTitle => 'Архив';

  @override
  String get newList => 'Новый список';

  @override
  String get editList => 'Изменить список';

  @override
  String get createList => 'Создать список';

  @override
  String get saveAction => 'Сохранить';

  @override
  String get nameLabel => 'Название';

  @override
  String get nameRequired => 'Введите название';

  @override
  String colourLabel(String name) {
    return 'Цвет · $name';
  }

  @override
  String get colourBlue => 'Синий';

  @override
  String get colourViolet => 'Фиолетовый';

  @override
  String get colourMint => 'Мятный';

  @override
  String get colourAmber => 'Янтарный';

  @override
  String get colourRose => 'Розовый';

  @override
  String get colourSlate => 'Серый';

  @override
  String get insideLabel => 'Внутри';

  @override
  String get insideNone => 'Не вложен';

  @override
  String get favouriteLabel => 'В избранном';

  @override
  String get favouriteOn => 'Избранное';

  @override
  String listInside(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'открыто: $count',
      zero: 'всё сделано',
    );
    return 'В «$name» · $_temp0';
  }

  @override
  String get listActions => 'Действия со списком';

  @override
  String addToList(String name) {
    return 'Добавить в «$name»…';
  }

  @override
  String get emptyListTitle => 'Этот список пуст';

  @override
  String get emptyListBody => 'Добавьте задачу внизу или начните с раздела.';

  @override
  String get emptyInboxBody => 'Здесь появляются задачи без списка.';

  @override
  String get addFavourite => 'Добавить в избранное';

  @override
  String get removeFavourite => 'Убрать из избранного';

  @override
  String get duplicate => 'Дублировать';

  @override
  String copyName(String name) {
    return '$name (копия)';
  }

  @override
  String duplicated(String name) {
    return '«$name»: копия создана';
  }

  @override
  String get archiveAction => 'В архив';

  @override
  String archived(String name) {
    return '«$name» в архиве';
  }

  @override
  String get restoreAction => 'Восстановить';

  @override
  String restored(String name) {
    return '«$name» восстановлен';
  }

  @override
  String archiveSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count списка, скрыты в других местах',
      many: '$count списков, скрыты в других местах',
      few: '$count списка, скрыты в других местах',
      one: '$count список, скрыт в других местах',
      zero: 'Архив пуст',
    );
    return '$_temp0';
  }

  @override
  String get emptyArchiveTitle => 'В архиве пусто';

  @override
  String get emptyArchiveBody =>
      'Отправьте список в архив, чтобы скрыть его и сохранить задачи.';

  @override
  String taskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи',
      many: '$count задач',
      few: '$count задачи',
      one: '$count задача',
    );
    return '$_temp0';
  }

  @override
  String sectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раздела',
      many: '$count разделов',
      few: '$count раздела',
      one: '$count раздел',
    );
    return '$_temp0';
  }

  @override
  String get deleteList => 'Удалить список';

  @override
  String deleteNamedTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String deleteListBody(String sections, String tasks) {
    return 'Содержимое тоже будет удалено: $sections, $tasks. Чтобы всё сохранить, отправьте список в архив.';
  }

  @override
  String get archiveInstead => 'Лучше в архив';

  @override
  String get addSection => 'Добавить раздел';

  @override
  String get renameSection => 'Переименовать раздел';

  @override
  String get deleteSection => 'Удалить раздел';

  @override
  String deleteSectionBody(String tasks) {
    return 'Задачи в нём тоже будут удалены: $tasks.';
  }

  @override
  String sectionActions(String name) {
    return 'Действия с «$name»';
  }

  @override
  String foldSection(String name) {
    return 'Свернуть «$name»';
  }

  @override
  String unfoldSection(String name) {
    return 'Развернуть «$name»';
  }

  @override
  String deletedNamed(String name) {
    return '«$name» удалено';
  }

  @override
  String get deleteAction => 'Удалить';

  @override
  String get priorityNone => 'Нет';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get priorityMedium => 'Средний';

  @override
  String get menuSetPriority => 'Задать приоритет';

  @override
  String get menuMoveToList => 'Переместить в список';

  @override
  String movedTo(String name) {
    return 'Перемещено в «$name»';
  }

  @override
  String get listLabel => 'Список';

  @override
  String get sectionLabel => 'Раздел';

  @override
  String get noSection => 'Без раздела';

  @override
  String get labelsNone => 'Нет';

  @override
  String subtasksSection(int done, int total) {
    return 'Подзадачи · $done из $total';
  }

  @override
  String get subtasksEmpty => 'Подзадачи';

  @override
  String subtaskProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String get addSubtask => 'Добавить подзадачу';

  @override
  String get newLabel => 'Новая метка';

  @override
  String get renameLabel => 'Переименовать метку';

  @override
  String get deleteLabel => 'Удалить метку';

  @override
  String get labelTaken => 'Такая метка уже есть';

  @override
  String get labelActions => 'Действия с меткой';

  @override
  String get findOrCreate => 'Найти или создать';

  @override
  String createNamed(String name) {
    return 'Создать «$name»';
  }

  @override
  String get doneAction => 'Готово';

  @override
  String labelsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count метки',
      many: '$count меток',
      few: '$count метки',
      one: '$count метка',
      zero: 'Меток пока нет',
    );
    return '$_temp0';
  }

  @override
  String get emptyLabelsTitle => 'Меток пока нет';

  @override
  String get emptyLabelsBody =>
      'Метки объединяют задачи из разных списков, например «звонок» или «быстро».';

  @override
  String get emptyLabelTitle => 'Здесь всё сделано';

  @override
  String get emptyLabelBody => 'Здесь появятся открытые задачи с этой меткой.';

  @override
  String addWithLabel(String name) {
    return 'Добавить с меткой $name…';
  }

  @override
  String labelSubtitle(int count, int lists) {
    String _temp0 = intl.Intl.pluralLogic(
      lists,
      locale: localeName,
      other: '$lists списка',
      many: '$lists списков',
      few: '$lists списка',
      one: '$lists список',
    );
    return 'Открыто: $count · $_temp0';
  }

  @override
  String get timeLabel => 'Время';

  @override
  String get timePick => 'Выбрать время…';

  @override
  String get timeNone => 'Без времени';

  @override
  String get durationLabel => 'Длительность';

  @override
  String get durationNone => 'Не указана';

  @override
  String get deadlineLabel => 'Крайний срок';

  @override
  String get deadlineNone => 'Без срока';

  @override
  String deadlineBy(String day) {
    return 'Срок: $day';
  }

  @override
  String get repeatLabel => 'Повтор';

  @override
  String get repeatNone => 'Не повторять';

  @override
  String get repeatCustom => 'Своё правило…';

  @override
  String get repeatEveryDay => 'Каждый день';

  @override
  String repeatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count дня',
      many: 'Каждые $count дней',
      few: 'Каждые $count дня',
      one: 'Каждый $count день',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryWeek => 'Каждую неделю';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count недели',
      many: 'Каждые $count недель',
      few: 'Каждые $count недели',
      one: 'Каждую $count неделю',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryMonth => 'Каждый месяц';

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count месяца',
      many: 'Каждые $count месяцев',
      few: 'Каждые $count месяца',
      one: 'Каждый $count месяц',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryYear => 'Каждый год';

  @override
  String repeatYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count года',
      many: 'Каждые $count лет',
      few: 'Каждые $count года',
      one: 'Каждый $count год',
    );
    return '$_temp0';
  }

  @override
  String get repeatWorkdays => 'С понедельника по пятницу';

  @override
  String repeatFromDone(String rule) {
    return '$rule, после выполнения';
  }

  @override
  String get repeatFromDoneLabel => 'Считать от выполнения';

  @override
  String get repeatLess => 'Меньше';

  @override
  String get repeatMore => 'Больше';

  @override
  String repeatNext(String title, String day) {
    return '«$title»: готово. Следующий раз: $day';
  }

  @override
  String get unitDay => 'Дни';

  @override
  String get unitWeek => 'Недели';

  @override
  String get unitMonth => 'Месяцы';

  @override
  String get unitYear => 'Годы';

  @override
  String lengthMinutes(int count) {
    return '$count мин';
  }

  @override
  String lengthHours(int count) {
    return '$count ч';
  }

  @override
  String lengthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get remindersLabel => 'Напоминания';

  @override
  String get remindersNone => 'Нет';

  @override
  String get reminderAtTime => 'В назначенное время';

  @override
  String reminderBefore(String length) {
    return 'За $length';
  }

  @override
  String get remindersOff =>
      'Уведомления для приложения выключены. Их можно включить в настройках телефона.';

  @override
  String get autoReminder => 'Напоминать в назначенное время';

  @override
  String get keepAsTyped => 'Оставить текстом';

  @override
  String get readText => 'Распознать даты';

  @override
  String get quickAddExample => 'Например, «Позвонить Анне завтра в 9 #Работа»';

  @override
  String get viewOptions => 'Вид';

  @override
  String get layoutLabel => 'Отображение';

  @override
  String get layoutList => 'Список';

  @override
  String get layoutBoard => 'Доска';

  @override
  String get sortLabel => 'Сортировка';

  @override
  String get sortManual => 'Свой порядок';

  @override
  String get sortDate => 'Дата';

  @override
  String get sortName => 'Название';

  @override
  String get sortCreated => 'Сначала новые';

  @override
  String get groupLabel => 'Группировка';

  @override
  String get groupNone => 'Без групп';

  @override
  String get overdue => 'Просрочено';

  @override
  String get noDate => 'Без даты';

  @override
  String get noLabel => 'Без метки';

  @override
  String get anyDate => 'Любая дата';

  @override
  String get next7Days => 'Ближайшие 7 дней';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchLabel => 'Искать в названиях и заметках';

  @override
  String get searchHintTitle => 'Найдите любую задачу';

  @override
  String get searchHintBody =>
      'Введите слово или уточните поиск кнопками выше.';

  @override
  String get nothingFoundTitle => 'Ничего не найдено';

  @override
  String get nothingFoundBody => 'Попробуйте меньше слов или условий.';

  @override
  String get clearText => 'Очистить текст';

  @override
  String get completedLabel => 'Выполненные';

  @override
  String get filtersSection => 'Фильтры';

  @override
  String get saveFilter => 'Сохранить как фильтр';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String filterSaved(String name) {
    return 'Фильтр «$name» сохранён';
  }

  @override
  String get filterActions => 'Действия с фильтром';

  @override
  String get renameFilter => 'Переименовать фильтр';

  @override
  String get deleteFilter => 'Удалить фильтр';

  @override
  String get calendarTitle => 'Календарь';

  @override
  String get calendarEmpty => 'На этот день ничего не запланировано.';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get selectAction => 'Выбрать';

  @override
  String selectNamed(String title) {
    return 'Выбрать «$title»';
  }

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get endSelection => 'Завершить выбор';

  @override
  String get addLabels => 'Добавить метки';

  @override
  String tasksChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи изменено',
      many: '$count задач изменено',
      few: '$count задачи изменены',
      one: '$count задача изменена',
    );
    return '$_temp0';
  }

  @override
  String get accentLabel => 'Цвет';

  @override
  String get accentDefault => 'Стандартный';

  @override
  String get colourTeal => 'Бирюзовый';

  @override
  String get swipesSection => 'Смахивания';

  @override
  String get swipeRightLabel => 'Вправо';

  @override
  String get swipeLeftLabel => 'Влево';

  @override
  String get swipeNothing => 'Ничего';

  @override
  String get backupsLabel => 'Резервные копии';

  @override
  String get backupsDaily => 'Ежедневно, на этом телефоне';

  @override
  String get noBackups => 'Резервных копий пока нет.';

  @override
  String get backupFailed =>
      'Ничего не заменено: не удалось сначала сохранить текущие задачи.';

  @override
  String get progressTitle => 'Прогресс';

  @override
  String doneToday(int count) {
    return 'Сегодня выполнено: $count';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня подряд',
      many: '$count дней подряд',
      few: '$count дня подряд',
      one: '$count день подряд',
      zero: 'Достигните цели, чтобы начать серию',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Последние 7 дней';

  @override
  String get goalLabel => 'Цель на день';

  @override
  String get goalOff => 'Без цели';

  @override
  String goalLine(int count) {
    return 'Линия: цель $count в день';
  }

  @override
  String get historyTitle => 'История';

  @override
  String get clearHistory => 'Очистить';

  @override
  String get historyCleared => 'История очищена';

  @override
  String get historyEmptyTitle => 'Пока ничего не выполнено';

  @override
  String get historyEmptyBody =>
      'Выполненные задачи появятся здесь и останутся после удаления.';

  @override
  String get commentsTitle => 'Комментарии и файлы';

  @override
  String get commentLabel => 'Комментарий';

  @override
  String get addComment => 'Добавить комментарий';

  @override
  String get attachFile => 'Прикрепить файл';

  @override
  String get attachFailed => 'Не удалось прикрепить файл.';

  @override
  String get fileMissing => 'Этого файла нет на телефоне.';

  @override
  String get deleteComment => 'Удалить комментарий';

  @override
  String get commentDeleted => 'Комментарий удалён';

  @override
  String get templatesTitle => 'Шаблоны';

  @override
  String get templatesSubtitle =>
      'Нажмите, чтобы создать из шаблона новый список.';

  @override
  String get ownTemplates => 'Ваши шаблоны';

  @override
  String get builtInTemplates => 'Готовые шаблоны';

  @override
  String get saveAsTemplate => 'Сохранить как шаблон';

  @override
  String templateSaved(String name) {
    return 'Шаблон «$name» сохранён';
  }

  @override
  String deleteTemplate(String name) {
    return 'Удалить шаблон «$name»';
  }

  @override
  String get templateTrip => 'Поездка';

  @override
  String get templateTripTasks =>
      '# Заранее\n- Купить билеты\n- Забронировать жильё\n- Проверить паспорт и документы\n# Собрать\n- Одежда\n- Зарядные устройства\n- Лекарства\n# Последний день\n- Освободить холодильник\n- Выключить свет и отопление';

  @override
  String get templateEvent => 'Праздник';

  @override
  String get templateEventTasks =>
      '# План\n- Выбрать дату\n- Составить список гостей\n- Разослать приглашения\n# Место и еда\n- Найти место\n- Заказать еду и напитки\n# В день праздника\n- Подготовить помещение\n- Встретить гостей';

  @override
  String get templateReview => 'Обзор недели';

  @override
  String get templateReviewTasks =>
      '- Разобрать входящие\n- Посмотреть просроченное\n- Проверить ближайшие семь дней\n- Выбрать три цели на неделю';

  @override
  String get widgetEmpty => 'На сегодня всё готово';
}
