// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Minder';

  @override
  String get navHome => 'Главная';

  @override
  String get navLists => 'Списки';

  @override
  String get navKanban => 'Канбан';

  @override
  String get navMatrix => 'Матрица';

  @override
  String get navCreate => 'Создать';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonCreate => 'Создать';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get commonChange => 'Изменить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonSettings => 'Настройки';

  @override
  String get commonMore => 'Ещё';

  @override
  String get unitHour => 'ч';

  @override
  String get unitMinute => 'мин';

  @override
  String get unitSecond => 'сек';

  @override
  String get newElementTitle => 'Новый элемент';

  @override
  String get newElementList => 'Список';

  @override
  String get newElementBoard => 'Доска канбан';

  @override
  String get newElementMatrixTask => 'Задача матрицы';

  @override
  String get homeNine => 'Девять дел';

  @override
  String get homeNineBig => 'Большое';

  @override
  String get homeNineMedium => 'Средние';

  @override
  String get homeNineSmall => 'Маленькие';

  @override
  String get homeNineEmpty => 'Дела не заполнены';

  @override
  String homeNineCompleted(int done, int total) {
    return '$done/$total завершено';
  }

  @override
  String get homeLists => 'Списки';

  @override
  String get homeListsFree => 'Сейчас без расписания';

  @override
  String get homeListsFreeHint => 'Время твоё';

  @override
  String get homeListsCreateFirst => 'Создать первый список';

  @override
  String get homeMatrix => 'Матрица';

  @override
  String get homeMatrixImportant => 'Важно';

  @override
  String get homeMatrixUrgent => 'Срочно';

  @override
  String get homeKanban => 'Канбан';

  @override
  String get homeKanbanAddFirst => 'Добавить первую доску';

  @override
  String get homeKanbanNothingDue => 'Ближайших дедлайнов нет';

  @override
  String get quadrantImportantUrgent => 'Важно и срочно';

  @override
  String get quadrantImportantNotUrgent => 'Важно и несрочно';

  @override
  String get quadrantNotImportantUrgent => 'Неважно и срочно';

  @override
  String get quadrantNotImportantNotUrgent => 'Неважно и несрочно';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get dialogNewListTitle => 'Новый список';

  @override
  String get dialogNewListHint => 'Название списка...';

  @override
  String get dialogNewBoardTitle => 'Новая доска';

  @override
  String get dialogNewBoardHint => 'Название доски...';

  @override
  String get commonComingSoon => 'Скоро здесь';

  @override
  String get commonDone => 'Готово';

  @override
  String get timeNone => 'Без времени';

  @override
  String get confirmDeleteTitle => 'Удалить?';

  @override
  String get confirmIrreversible => 'Это действие нельзя отменить';

  @override
  String get listsTitle => 'Списки';

  @override
  String get listsEmptyTitle => 'Нет списков';

  @override
  String get listsEmptyHint => 'Создай первый список';

  @override
  String get listActionTime => 'Время';

  @override
  String get listRenameTitle => 'Изменить список';

  @override
  String get listDeleteMessage =>
      'Список и все его пункты будут удалены. Это действие нельзя отменить';

  @override
  String get listWindowTitle => 'Время списка';

  @override
  String get listWindowStart => 'Начало';

  @override
  String get listWindowEnd => 'Конец';

  @override
  String get listWindowClear => 'Убрать время';

  @override
  String get listWindowSame => 'Начало и конец совпадают';

  @override
  String listWindowConflict(String name, String window) {
    return 'Пересекается со списком «$name» ($window)';
  }

  @override
  String get listClearDone => 'Очистить\nготовые';

  @override
  String get listClearDoneTitle => 'Очистить готовые?';

  @override
  String get listClearDoneMessage =>
      'Выполненные пункты будут удалены. Это действие нельзя отменить';

  @override
  String get listClearDoneConfirm => 'Очистить';

  @override
  String get listNewItemHint => 'Новый пункт...';

  @override
  String get listItemTimeTitle => 'Время пункта';

  @override
  String get listItemTimeHint => '5 минут...';

  @override
  String get listItemEditTitle => 'Пункт';

  @override
  String get listItemTitleHint => 'Название пункта...';

  @override
  String listRemaining(String time) {
    return 'Осталось: $time';
  }

  @override
  String listProgress(int done, int total) {
    return '$done из $total выполнено';
  }

  @override
  String get listReset => 'Сбросить список';

  @override
  String get listEmptyItems => 'Добавь первый пункт';

  @override
  String get listAddItem => 'Добавить пункт';

  @override
  String get commonOk => 'Понятно';

  @override
  String get matrixTitle => 'Матрица';

  @override
  String get quadrantShort1 => 'Важно\nСрочно';

  @override
  String get quadrantShort2 => 'Важно\nНесрочно';

  @override
  String get quadrantShort3 => 'Неважно\nСрочно';

  @override
  String get quadrantShort4 => 'Неважно\nНесрочно';

  @override
  String get quadrantAdvice1 => 'Делай сейчас';

  @override
  String get quadrantAdvice2 => 'Добавь в планы';

  @override
  String get quadrantAdvice3 => 'Поручи кому-то';

  @override
  String get quadrantAdvice4 => 'Отложи или удали';

  @override
  String matrixInWork(int inWork, int total) {
    return '$inWork/$total в работе';
  }

  @override
  String get matrixNotFilled => 'Не заполнено';

  @override
  String get matrixQuadrantEmpty =>
      'Здесь пока пусто. Нажми «+», чтобы добавить задачу';

  @override
  String get matrixNewTaskTitle => 'Новая задача';

  @override
  String get matrixNewTaskHint => 'Название задачи...';

  @override
  String get matrixAddTask => 'Добавить задачу';

  @override
  String get matrixMove => 'Переместить';

  @override
  String get matrixMoveTitle => 'Переместить в';

  @override
  String get matrixChooseQuadrant => 'Квадрант';

  @override
  String get matrixDeleteInWork =>
      'Задача в работе: дело в «Девяти делах» тоже удалится. Это действие нельзя отменить';

  @override
  String get matrixInWorkHint => 'В работе. Закрой в «Девяти делах»';

  @override
  String get nineTitle => 'Девять дел';

  @override
  String get nineSlotsFullTitle => 'Все слоты заняты';

  @override
  String get nineSlotsFullMessage =>
      'В «Девяти делах» нет свободных мест. Заверши или удали дело, чтобы освободить слот';

  @override
  String get nineTitleHint => 'Название дела...';

  @override
  String get nineSizeHint => 'Выбрать';

  @override
  String get nineTimeHint => '5 минут...';

  @override
  String get nineSizeBig => 'Большое';

  @override
  String get nineSizeMedium => 'Среднее';

  @override
  String get nineSizeSmall => 'Маленькое';

  @override
  String nineSizeFull(String size) {
    return '$size (мест нет)';
  }

  @override
  String get kanbanTitle => 'Канбан';

  @override
  String get kanbanEmptyTitle => 'Нет досок';

  @override
  String get kanbanEmptyHint => 'Создай первую доску';

  @override
  String get boardLabelImportant => 'Важное!';

  @override
  String get boardLabelDeadlines => 'Дедлайны!';

  @override
  String get boardLabelManyTasks => 'Много задач';

  @override
  String get boardLabelNoProblems => 'Нет проблем';

  @override
  String get statusNotStarted => 'Не начаты';

  @override
  String get statusInProgress => 'В работе';

  @override
  String get statusDone => 'Выполнено';

  @override
  String get priorityNone => 'Нет';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get priorityMedium => 'Средний';

  @override
  String get priorityHigh => 'Высокий';

  @override
  String get kanbanAddCard => 'Добавить карточку';

  @override
  String get kanbanDeleteBoard => 'Удалить доску';

  @override
  String get kanbanDeleteBoardMessage =>
      'Доска и все её карточки будут удалены. Это действие нельзя отменить';

  @override
  String get cardPriority => 'Приоритет';

  @override
  String get cardDeadline => 'Дедлайн';

  @override
  String get cardDescription => 'Описание';

  @override
  String get cardTitleHint => 'Название карточки...';

  @override
  String get cardDescriptionHint => 'Добавь описание...';

  @override
  String get cardNoDeadline => 'Без дедлайна';

  @override
  String get cardClearDeadline => 'Убрать дедлайн';

  @override
  String get cardDelete => 'Удалить карточку';

  @override
  String get cardUntitled => 'Без названия';

  @override
  String get nineSectionBig => 'Одно большое';

  @override
  String get nineSectionMedium => 'Три средних';

  @override
  String get nineSectionSmall => 'Пять маленьких';

  @override
  String nineProgress(int done, int total) {
    return '$done из $total завершено';
  }

  @override
  String get nineEmptyHint => 'Можно добавить до девяти дел';

  @override
  String get nineFinishDay => 'Завершить день';

  @override
  String get nineFinishTitle => 'Завершить?';

  @override
  String get nineFinishMessage =>
      'Будут удалены все выполненные задачи. Это действие нельзя отменить';

  @override
  String get nineFinishConfirm => 'Завершить';

  @override
  String get nineAdd => 'Добавить дело';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get inbox => 'Входящие';

  @override
  String get quickNote => 'Быстрая запись';

  @override
  String get noteHint => 'Запишите мысль или задачу';

  @override
  String get review => 'Разобрать входящие';

  @override
  String get skipNote => 'Пропустить';

  @override
  String get planDate => 'Запланировать';

  @override
  String get plannedNotes => 'Запланировано';

  @override
  String get ideasArchive => 'Архив идей';

  @override
  String get noteTrash => 'Корзина';

  @override
  String get restoreNote => 'Во входящие';

  @override
  String get emptyNotes => 'Здесь пока пусто';

  @override
  String get noteError => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get noteSaved => 'Запись во входящих';

  @override
  String get noteToday => 'Сегодня';

  @override
  String get noteEdit => 'Изменить запись';
}
