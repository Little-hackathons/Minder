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
  String get settingsLanguageSoon => 'Скоро здесь будет выбор языка';

  @override
  String get settingsGallery => 'Витрина компонентов (debug)';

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
}
