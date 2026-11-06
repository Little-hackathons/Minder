// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Minder';

  @override
  String get navHome => 'Home';

  @override
  String get navLists => 'Lists';

  @override
  String get navKanban => 'Kanban';

  @override
  String get navMatrix => 'Matrix';

  @override
  String get navCreate => 'Create';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonChange => 'Change';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonMore => 'More';

  @override
  String get unitHour => 'h';

  @override
  String get unitMinute => 'min';

  @override
  String get unitSecond => 'sec';

  @override
  String get newElementTitle => 'New item';

  @override
  String get newElementList => 'List';

  @override
  String get newElementBoard => 'Kanban board';

  @override
  String get newElementMatrixTask => 'Matrix task';

  @override
  String get homeNine => 'Nine things';

  @override
  String get homeNineBig => 'Big';

  @override
  String get homeNineMedium => 'Medium';

  @override
  String get homeNineSmall => 'Small';

  @override
  String get homeNineEmpty => 'Nothing planned yet';

  @override
  String homeNineCompleted(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get homeLists => 'Lists';

  @override
  String get homeListsFree => 'Nothing scheduled';

  @override
  String get homeListsFreeHint => 'Your time is yours';

  @override
  String get homeListsCreateFirst => 'Create your first list';

  @override
  String get homeMatrix => 'Matrix';

  @override
  String get homeMatrixImportant => 'Important';

  @override
  String get homeMatrixUrgent => 'Urgent';

  @override
  String get homeKanban => 'Kanban';

  @override
  String get homeKanbanAddFirst => 'Add your first board';

  @override
  String get homeKanbanNothingDue => 'No upcoming deadlines';

  @override
  String get quadrantImportantUrgent => 'Important and urgent';

  @override
  String get quadrantImportantNotUrgent => 'Important, not urgent';

  @override
  String get quadrantNotImportantUrgent => 'Urgent, not important';

  @override
  String get quadrantNotImportantNotUrgent => 'Neither important nor urgent';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSoon => 'Language selection is coming here';

  @override
  String get settingsGallery => 'Component gallery (debug)';

  @override
  String get dialogNewListTitle => 'New list';

  @override
  String get dialogNewListHint => 'List name...';

  @override
  String get dialogNewBoardTitle => 'New board';

  @override
  String get dialogNewBoardHint => 'Board name...';

  @override
  String get commonComingSoon => 'Coming soon';
}
