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

  /// No description provided for @settingsLanguageSoon.
  ///
  /// In ru, this message translates to:
  /// **'Скоро здесь будет выбор языка'**
  String get settingsLanguageSoon;

  /// No description provided for @settingsGallery.
  ///
  /// In ru, this message translates to:
  /// **'Витрина компонентов (debug)'**
  String get settingsGallery;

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
