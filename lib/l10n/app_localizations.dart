import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru')
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Minder'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navLists.
  ///
  /// In ru, this message translates to:
  /// **'Списки'**
  String get navLists;

  /// No description provided for @navKanban.
  ///
  /// In ru, this message translates to:
  /// **'Канбан'**
  String get navKanban;

  /// No description provided for @navMatrix.
  ///
  /// In ru, this message translates to:
  /// **'Матрица'**
  String get navMatrix;

  /// No description provided for @navCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get navCreate;

  /// No description provided for @commonCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get commonCancel;

  /// No description provided for @commonCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get commonCreate;

  /// No description provided for @commonAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get commonAdd;

  /// No description provided for @commonChange.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get commonChange;

  /// No description provided for @commonDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// No description provided for @commonBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get commonBack;

  /// No description provided for @commonSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get commonSettings;

  /// No description provided for @commonMore.
  ///
  /// In ru, this message translates to:
  /// **'Ещё'**
  String get commonMore;

  /// No description provided for @unitHour.
  ///
  /// In ru, this message translates to:
  /// **'ч'**
  String get unitHour;

  /// No description provided for @unitMinute.
  ///
  /// In ru, this message translates to:
  /// **'мин'**
  String get unitMinute;

  /// No description provided for @unitSecond.
  ///
  /// In ru, this message translates to:
  /// **'сек'**
  String get unitSecond;

  /// No description provided for @newElementTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый элемент'**
  String get newElementTitle;

  /// No description provided for @newElementList.
  ///
  /// In ru, this message translates to:
  /// **'Список'**
  String get newElementList;

  /// No description provided for @newElementBoard.
  ///
  /// In ru, this message translates to:
  /// **'Доска канбан'**
  String get newElementBoard;

  /// No description provided for @newElementMatrixTask.
  ///
  /// In ru, this message translates to:
  /// **'Задача матрицы'**
  String get newElementMatrixTask;

  /// No description provided for @homeNine.
  ///
  /// In ru, this message translates to:
  /// **'Девять дел'**
  String get homeNine;

  /// No description provided for @homeNineBig.
  ///
  /// In ru, this message translates to:
  /// **'Большое'**
  String get homeNineBig;

  /// No description provided for @homeNineMedium.
  ///
  /// In ru, this message translates to:
  /// **'Средние'**
  String get homeNineMedium;

  /// No description provided for @homeNineSmall.
  ///
  /// In ru, this message translates to:
  /// **'Маленькие'**
  String get homeNineSmall;

  /// No description provided for @homeNineEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Дела не заполнены'**
  String get homeNineEmpty;

  /// No description provided for @homeNineCompleted.
  ///
  /// In ru, this message translates to:
  /// **'{done}/{total} завершено'**
  String homeNineCompleted(int done, int total);

  /// No description provided for @homeLists.
  ///
  /// In ru, this message translates to:
  /// **'Списки'**
  String get homeLists;

  /// No description provided for @homeListsFree.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас без расписания'**
  String get homeListsFree;

  /// No description provided for @homeListsFreeHint.
  ///
  /// In ru, this message translates to:
  /// **'Время твоё'**
  String get homeListsFreeHint;

  /// No description provided for @homeListsCreateFirst.
  ///
  /// In ru, this message translates to:
  /// **'Создать первый список'**
  String get homeListsCreateFirst;

  /// No description provided for @homeMatrix.
  ///
  /// In ru, this message translates to:
  /// **'Матрица'**
  String get homeMatrix;

  /// No description provided for @homeMatrixImportant.
  ///
  /// In ru, this message translates to:
  /// **'Важно'**
  String get homeMatrixImportant;

  /// No description provided for @homeMatrixUrgent.
  ///
  /// In ru, this message translates to:
  /// **'Срочно'**
  String get homeMatrixUrgent;

  /// No description provided for @homeKanban.
  ///
  /// In ru, this message translates to:
  /// **'Канбан'**
  String get homeKanban;

  /// No description provided for @homeKanbanAddFirst.
  ///
  /// In ru, this message translates to:
  /// **'Добавить первую доску'**
  String get homeKanbanAddFirst;

  /// No description provided for @homeKanbanNothingDue.
  ///
  /// In ru, this message translates to:
  /// **'Ближайших дедлайнов нет'**
  String get homeKanbanNothingDue;

  /// No description provided for @quadrantImportantUrgent.
  ///
  /// In ru, this message translates to:
  /// **'Важно и срочно'**
  String get quadrantImportantUrgent;

  /// No description provided for @quadrantImportantNotUrgent.
  ///
  /// In ru, this message translates to:
  /// **'Важно и несрочно'**
  String get quadrantImportantNotUrgent;

  /// No description provided for @quadrantNotImportantUrgent.
  ///
  /// In ru, this message translates to:
  /// **'Неважно и срочно'**
  String get quadrantNotImportantUrgent;

  /// No description provided for @quadrantNotImportantNotUrgent.
  ///
  /// In ru, this message translates to:
  /// **'Неважно и несрочно'**
  String get quadrantNotImportantNotUrgent;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @dialogNewListTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый список'**
  String get dialogNewListTitle;

  /// No description provided for @dialogNewListHint.
  ///
  /// In ru, this message translates to:
  /// **'Название списка...'**
  String get dialogNewListHint;

  /// No description provided for @dialogNewBoardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая доска'**
  String get dialogNewBoardTitle;

  /// No description provided for @dialogNewBoardHint.
  ///
  /// In ru, this message translates to:
  /// **'Название доски...'**
  String get dialogNewBoardHint;

  /// No description provided for @commonComingSoon.
  ///
  /// In ru, this message translates to:
  /// **'Скоро здесь'**
  String get commonComingSoon;

  /// No description provided for @commonDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get commonDone;

  /// No description provided for @timeNone.
  ///
  /// In ru, this message translates to:
  /// **'Без времени'**
  String get timeNone;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmIrreversible.
  ///
  /// In ru, this message translates to:
  /// **'Это действие нельзя отменить'**
  String get confirmIrreversible;

  /// No description provided for @listsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Списки'**
  String get listsTitle;

  /// No description provided for @listsEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нет списков'**
  String get listsEmptyTitle;

  /// No description provided for @listsEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Создай первый список'**
  String get listsEmptyHint;

  /// No description provided for @listActionTime.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get listActionTime;

  /// No description provided for @listRenameTitle.
  ///
  /// In ru, this message translates to:
  /// **'Изменить список'**
  String get listRenameTitle;

  /// No description provided for @listDeleteMessage.
  ///
  /// In ru, this message translates to:
  /// **'Список и все его пункты будут удалены. Это действие нельзя отменить'**
  String get listDeleteMessage;

  /// No description provided for @listWindowTitle.
  ///
  /// In ru, this message translates to:
  /// **'Время списка'**
  String get listWindowTitle;

  /// No description provided for @listWindowStart.
  ///
  /// In ru, this message translates to:
  /// **'Начало'**
  String get listWindowStart;

  /// No description provided for @listWindowEnd.
  ///
  /// In ru, this message translates to:
  /// **'Конец'**
  String get listWindowEnd;

  /// No description provided for @listWindowClear.
  ///
  /// In ru, this message translates to:
  /// **'Убрать время'**
  String get listWindowClear;

  /// No description provided for @listWindowSame.
  ///
  /// In ru, this message translates to:
  /// **'Начало и конец совпадают'**
  String get listWindowSame;

  /// No description provided for @listWindowConflict.
  ///
  /// In ru, this message translates to:
  /// **'Пересекается со списком «{name}» ({window})'**
  String listWindowConflict(String name, String window);

  /// No description provided for @listClearDone.
  ///
  /// In ru, this message translates to:
  /// **'Очистить\nготовые'**
  String get listClearDone;

  /// No description provided for @listClearDoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очистить готовые?'**
  String get listClearDoneTitle;

  /// No description provided for @listClearDoneMessage.
  ///
  /// In ru, this message translates to:
  /// **'Выполненные пункты будут удалены. Это действие нельзя отменить'**
  String get listClearDoneMessage;

  /// No description provided for @listClearDoneConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get listClearDoneConfirm;

  /// No description provided for @listNewItemHint.
  ///
  /// In ru, this message translates to:
  /// **'Новый пункт...'**
  String get listNewItemHint;

  /// No description provided for @listItemTimeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Время пункта'**
  String get listItemTimeTitle;

  /// No description provided for @listItemTimeHint.
  ///
  /// In ru, this message translates to:
  /// **'5 минут...'**
  String get listItemTimeHint;

  /// No description provided for @listItemEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пункт'**
  String get listItemEditTitle;

  /// No description provided for @listItemTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Название пункта...'**
  String get listItemTitleHint;

  /// No description provided for @listRemaining.
  ///
  /// In ru, this message translates to:
  /// **'Осталось: {time}'**
  String listRemaining(String time);

  /// No description provided for @listProgress.
  ///
  /// In ru, this message translates to:
  /// **'{done} из {total} выполнено'**
  String listProgress(int done, int total);

  /// No description provided for @listReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить список'**
  String get listReset;

  /// No description provided for @listEmptyItems.
  ///
  /// In ru, this message translates to:
  /// **'Добавь первый пункт'**
  String get listEmptyItems;

  /// No description provided for @listAddItem.
  ///
  /// In ru, this message translates to:
  /// **'Добавить пункт'**
  String get listAddItem;

  /// No description provided for @commonOk.
  ///
  /// In ru, this message translates to:
  /// **'Понятно'**
  String get commonOk;

  /// No description provided for @matrixTitle.
  ///
  /// In ru, this message translates to:
  /// **'Матрица'**
  String get matrixTitle;

  /// No description provided for @quadrantShort1.
  ///
  /// In ru, this message translates to:
  /// **'Важно\nСрочно'**
  String get quadrantShort1;

  /// No description provided for @quadrantShort2.
  ///
  /// In ru, this message translates to:
  /// **'Важно\nНесрочно'**
  String get quadrantShort2;

  /// No description provided for @quadrantShort3.
  ///
  /// In ru, this message translates to:
  /// **'Неважно\nСрочно'**
  String get quadrantShort3;

  /// No description provided for @quadrantShort4.
  ///
  /// In ru, this message translates to:
  /// **'Неважно\nНесрочно'**
  String get quadrantShort4;

  /// No description provided for @quadrantAdvice1.
  ///
  /// In ru, this message translates to:
  /// **'Делай сейчас'**
  String get quadrantAdvice1;

  /// No description provided for @quadrantAdvice2.
  ///
  /// In ru, this message translates to:
  /// **'Добавь в планы'**
  String get quadrantAdvice2;

  /// No description provided for @quadrantAdvice3.
  ///
  /// In ru, this message translates to:
  /// **'Поручи кому-то'**
  String get quadrantAdvice3;

  /// No description provided for @quadrantAdvice4.
  ///
  /// In ru, this message translates to:
  /// **'Отложи или удали'**
  String get quadrantAdvice4;

  /// No description provided for @matrixInWork.
  ///
  /// In ru, this message translates to:
  /// **'{inWork}/{total} в работе'**
  String matrixInWork(int inWork, int total);

  /// No description provided for @matrixNotFilled.
  ///
  /// In ru, this message translates to:
  /// **'Не заполнено'**
  String get matrixNotFilled;

  /// No description provided for @matrixQuadrantEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь пока пусто. Нажми «+», чтобы добавить задачу'**
  String get matrixQuadrantEmpty;

  /// No description provided for @matrixNewTaskTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая задача'**
  String get matrixNewTaskTitle;

  /// No description provided for @matrixNewTaskHint.
  ///
  /// In ru, this message translates to:
  /// **'Название задачи...'**
  String get matrixNewTaskHint;

  /// No description provided for @matrixAddTask.
  ///
  /// In ru, this message translates to:
  /// **'Добавить задачу'**
  String get matrixAddTask;

  /// No description provided for @matrixMove.
  ///
  /// In ru, this message translates to:
  /// **'Переместить'**
  String get matrixMove;

  /// No description provided for @matrixMoveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переместить в'**
  String get matrixMoveTitle;

  /// No description provided for @matrixChooseQuadrant.
  ///
  /// In ru, this message translates to:
  /// **'Квадрант'**
  String get matrixChooseQuadrant;

  /// No description provided for @matrixDeleteInWork.
  ///
  /// In ru, this message translates to:
  /// **'Задача в работе: дело в «Девяти делах» тоже удалится. Это действие нельзя отменить'**
  String get matrixDeleteInWork;

  /// No description provided for @matrixInWorkHint.
  ///
  /// In ru, this message translates to:
  /// **'В работе. Закрой в «Девяти делах»'**
  String get matrixInWorkHint;

  /// No description provided for @nineTitle.
  ///
  /// In ru, this message translates to:
  /// **'Девять дел'**
  String get nineTitle;

  /// No description provided for @nineSlotsFullTitle.
  ///
  /// In ru, this message translates to:
  /// **'Все слоты заняты'**
  String get nineSlotsFullTitle;

  /// No description provided for @nineSlotsFullMessage.
  ///
  /// In ru, this message translates to:
  /// **'В «Девяти делах» нет свободных мест. Заверши или удали дело, чтобы освободить слот'**
  String get nineSlotsFullMessage;

  /// No description provided for @nineTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Название дела...'**
  String get nineTitleHint;

  /// No description provided for @nineSizeHint.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get nineSizeHint;

  /// No description provided for @nineTimeHint.
  ///
  /// In ru, this message translates to:
  /// **'5 минут...'**
  String get nineTimeHint;

  /// No description provided for @nineSizeBig.
  ///
  /// In ru, this message translates to:
  /// **'Большое'**
  String get nineSizeBig;

  /// No description provided for @nineSizeMedium.
  ///
  /// In ru, this message translates to:
  /// **'Среднее'**
  String get nineSizeMedium;

  /// No description provided for @nineSizeSmall.
  ///
  /// In ru, this message translates to:
  /// **'Маленькое'**
  String get nineSizeSmall;

  /// No description provided for @nineSizeFull.
  ///
  /// In ru, this message translates to:
  /// **'{size} (мест нет)'**
  String nineSizeFull(String size);

  /// No description provided for @kanbanTitle.
  ///
  /// In ru, this message translates to:
  /// **'Канбан'**
  String get kanbanTitle;

  /// No description provided for @kanbanEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нет досок'**
  String get kanbanEmptyTitle;

  /// No description provided for @kanbanEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Создай первую доску'**
  String get kanbanEmptyHint;

  /// No description provided for @boardLabelImportant.
  ///
  /// In ru, this message translates to:
  /// **'Важное!'**
  String get boardLabelImportant;

  /// No description provided for @boardLabelDeadlines.
  ///
  /// In ru, this message translates to:
  /// **'Дедлайны!'**
  String get boardLabelDeadlines;

  /// No description provided for @boardLabelManyTasks.
  ///
  /// In ru, this message translates to:
  /// **'Много задач'**
  String get boardLabelManyTasks;

  /// No description provided for @boardLabelNoProblems.
  ///
  /// In ru, this message translates to:
  /// **'Нет проблем'**
  String get boardLabelNoProblems;

  /// No description provided for @statusNotStarted.
  ///
  /// In ru, this message translates to:
  /// **'Не начаты'**
  String get statusNotStarted;

  /// No description provided for @statusInProgress.
  ///
  /// In ru, this message translates to:
  /// **'В работе'**
  String get statusInProgress;

  /// No description provided for @statusDone.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено'**
  String get statusDone;

  /// No description provided for @priorityNone.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get priorityNone;

  /// No description provided for @priorityLow.
  ///
  /// In ru, this message translates to:
  /// **'Низкий'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In ru, this message translates to:
  /// **'Средний'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In ru, this message translates to:
  /// **'Высокий'**
  String get priorityHigh;

  /// No description provided for @kanbanAddCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карточку'**
  String get kanbanAddCard;

  /// No description provided for @kanbanDeleteBoard.
  ///
  /// In ru, this message translates to:
  /// **'Удалить доску'**
  String get kanbanDeleteBoard;

  /// No description provided for @kanbanDeleteBoardMessage.
  ///
  /// In ru, this message translates to:
  /// **'Доска и все её карточки будут удалены. Это действие нельзя отменить'**
  String get kanbanDeleteBoardMessage;

  /// No description provided for @cardPriority.
  ///
  /// In ru, this message translates to:
  /// **'Приоритет'**
  String get cardPriority;

  /// No description provided for @cardDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Дедлайн'**
  String get cardDeadline;

  /// No description provided for @cardDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get cardDescription;

  /// No description provided for @cardTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Название карточки...'**
  String get cardTitleHint;

  /// No description provided for @cardDescriptionHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавь описание...'**
  String get cardDescriptionHint;

  /// No description provided for @cardNoDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Без дедлайна'**
  String get cardNoDeadline;

  /// No description provided for @cardClearDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Убрать дедлайн'**
  String get cardClearDeadline;

  /// No description provided for @cardDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить карточку'**
  String get cardDelete;

  /// No description provided for @cardUntitled.
  ///
  /// In ru, this message translates to:
  /// **'Без названия'**
  String get cardUntitled;

  /// No description provided for @nineSectionBig.
  ///
  /// In ru, this message translates to:
  /// **'Одно большое'**
  String get nineSectionBig;

  /// No description provided for @nineSectionMedium.
  ///
  /// In ru, this message translates to:
  /// **'Три средних'**
  String get nineSectionMedium;

  /// No description provided for @nineSectionSmall.
  ///
  /// In ru, this message translates to:
  /// **'Пять маленьких'**
  String get nineSectionSmall;

  /// No description provided for @nineProgress.
  ///
  /// In ru, this message translates to:
  /// **'{done} из {total} завершено'**
  String nineProgress(int done, int total);

  /// No description provided for @nineEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно добавить до девяти дел'**
  String get nineEmptyHint;

  /// No description provided for @nineFinishDay.
  ///
  /// In ru, this message translates to:
  /// **'Завершить день'**
  String get nineFinishDay;

  /// No description provided for @nineFinishTitle.
  ///
  /// In ru, this message translates to:
  /// **'Завершить?'**
  String get nineFinishTitle;

  /// No description provided for @nineFinishMessage.
  ///
  /// In ru, this message translates to:
  /// **'Будут удалены все выполненные задачи. Это действие нельзя отменить'**
  String get nineFinishMessage;

  /// No description provided for @nineFinishConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Завершить'**
  String get nineFinishConfirm;

  /// No description provided for @nineAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить дело'**
  String get nineAdd;

  /// No description provided for @settingsLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguage;

  /// No description provided for @inbox.
  ///
  /// In ru, this message translates to:
  /// **'Входящие'**
  String get inbox;

  /// No description provided for @quickNote.
  ///
  /// In ru, this message translates to:
  /// **'Быстрая запись'**
  String get quickNote;

  /// No description provided for @noteHint.
  ///
  /// In ru, this message translates to:
  /// **'Запишите мысль или задачу'**
  String get noteHint;

  /// No description provided for @review.
  ///
  /// In ru, this message translates to:
  /// **'Разобрать входящие'**
  String get review;

  /// No description provided for @skipNote.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get skipNote;

  /// No description provided for @planDate.
  ///
  /// In ru, this message translates to:
  /// **'Запланировать'**
  String get planDate;

  /// No description provided for @plannedNotes.
  ///
  /// In ru, this message translates to:
  /// **'Запланировано'**
  String get plannedNotes;

  /// No description provided for @ideasArchive.
  ///
  /// In ru, this message translates to:
  /// **'Архив идей'**
  String get ideasArchive;

  /// No description provided for @noteTrash.
  ///
  /// In ru, this message translates to:
  /// **'Корзина'**
  String get noteTrash;

  /// No description provided for @restoreNote.
  ///
  /// In ru, this message translates to:
  /// **'Во входящие'**
  String get restoreNote;

  /// No description provided for @emptyNotes.
  ///
  /// In ru, this message translates to:
  /// **'Здесь пока пусто'**
  String get emptyNotes;

  /// No description provided for @noteError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить. Попробуйте ещё раз.'**
  String get noteError;

  /// No description provided for @noteSaved.
  ///
  /// In ru, this message translates to:
  /// **'Запись во входящих'**
  String get noteSaved;

  /// No description provided for @noteToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get noteToday;

  /// No description provided for @noteEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить запись'**
  String get noteEdit;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
