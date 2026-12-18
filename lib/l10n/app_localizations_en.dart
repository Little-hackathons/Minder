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
  String get dialogNewListTitle => 'New list';

  @override
  String get dialogNewListHint => 'List name...';

  @override
  String get dialogNewBoardTitle => 'New board';

  @override
  String get dialogNewBoardHint => 'Board name...';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get commonDone => 'Done';

  @override
  String get timeNone => 'No time';

  @override
  String get confirmDeleteTitle => 'Delete?';

  @override
  String get confirmIrreversible => 'This can\'t be undone';

  @override
  String get listsTitle => 'Lists';

  @override
  String get listsEmptyTitle => 'No lists';

  @override
  String get listsEmptyHint => 'Create your first list';

  @override
  String get listActionTime => 'Time';

  @override
  String get listRenameTitle => 'Edit list';

  @override
  String get listDeleteMessage =>
      'The list and all its items will be deleted. This can\'t be undone';

  @override
  String get listWindowTitle => 'List time';

  @override
  String get listWindowStart => 'Start';

  @override
  String get listWindowEnd => 'End';

  @override
  String get listWindowClear => 'Remove time';

  @override
  String get listWindowSame => 'Start and end are the same';

  @override
  String listWindowConflict(String name, String window) {
    return 'Overlaps «$name» ($window)';
  }

  @override
  String get listClearDone => 'Clear\ndone';

  @override
  String get listClearDoneTitle => 'Clear done items?';

  @override
  String get listClearDoneMessage =>
      'Done items will be deleted. This can\'t be undone';

  @override
  String get listClearDoneConfirm => 'Clear';

  @override
  String get listNewItemHint => 'New item...';

  @override
  String get listItemTimeTitle => 'Item time';

  @override
  String get listItemTimeHint => '5 minutes...';

  @override
  String get listItemEditTitle => 'Item';

  @override
  String get listItemTitleHint => 'Item name...';

  @override
  String listRemaining(String time) {
    return 'Left: $time';
  }

  @override
  String listProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get listReset => 'Reset list';

  @override
  String get listEmptyItems => 'Add the first item';

  @override
  String get listAddItem => 'Add item';

  @override
  String get commonOk => 'Got it';

  @override
  String get matrixTitle => 'Matrix';

  @override
  String get quadrantShort1 => 'Important\nUrgent';

  @override
  String get quadrantShort2 => 'Important\nNot urgent';

  @override
  String get quadrantShort3 => 'Not important\nUrgent';

  @override
  String get quadrantShort4 => 'Not important\nNot urgent';

  @override
  String get quadrantAdvice1 => 'Do it now';

  @override
  String get quadrantAdvice2 => 'Schedule it';

  @override
  String get quadrantAdvice3 => 'Delegate it';

  @override
  String get quadrantAdvice4 => 'Postpone or drop';

  @override
  String matrixInWork(int inWork, int total) {
    return '$inWork/$total in progress';
  }

  @override
  String get matrixNotFilled => 'Empty';

  @override
  String get matrixQuadrantEmpty => 'Nothing here yet. Tap «+» to add a task';

  @override
  String get matrixNewTaskTitle => 'New task';

  @override
  String get matrixNewTaskHint => 'Task name...';

  @override
  String get matrixAddTask => 'Add task';

  @override
  String get matrixMove => 'Move';

  @override
  String get matrixMoveTitle => 'Move to';

  @override
  String get matrixChooseQuadrant => 'Quadrant';

  @override
  String get matrixDeleteInWork =>
      'The task is in progress: its item in Nine things will be deleted too. This can\'t be undone';

  @override
  String get matrixInWorkHint => 'In progress. Close it in Nine things';

  @override
  String get nineTitle => 'Nine things';

  @override
  String get nineSlotsFullTitle => 'All slots taken';

  @override
  String get nineSlotsFullMessage =>
      'Nine things has no free slots. Finish or delete an item to free one';

  @override
  String get nineTitleHint => 'Item name...';

  @override
  String get nineSizeHint => 'Choose';

  @override
  String get nineTimeHint => '5 minutes...';

  @override
  String get nineSizeBig => 'Big';

  @override
  String get nineSizeMedium => 'Medium';

  @override
  String get nineSizeSmall => 'Small';

  @override
  String nineSizeFull(String size) {
    return '$size (full)';
  }

  @override
  String get kanbanTitle => 'Kanban';

  @override
  String get kanbanEmptyTitle => 'No boards';

  @override
  String get kanbanEmptyHint => 'Create your first board';

  @override
  String get boardLabelImportant => 'Urgent!';

  @override
  String get boardLabelDeadlines => 'Deadlines!';

  @override
  String get boardLabelManyTasks => 'Busy';

  @override
  String get boardLabelNoProblems => 'All good';

  @override
  String get statusNotStarted => 'Not started';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDone => 'Done';

  @override
  String get priorityNone => 'None';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get kanbanAddCard => 'Add card';

  @override
  String get kanbanDeleteBoard => 'Delete board';

  @override
  String get kanbanDeleteBoardMessage =>
      'The board and all its cards will be deleted. This can\'t be undone';

  @override
  String get cardPriority => 'Priority';

  @override
  String get cardDeadline => 'Deadline';

  @override
  String get cardDescription => 'Description';

  @override
  String get cardTitleHint => 'Card name...';

  @override
  String get cardDescriptionHint => 'Add a description...';

  @override
  String get cardNoDeadline => 'No deadline';

  @override
  String get cardClearDeadline => 'Remove deadline';

  @override
  String get cardDelete => 'Delete card';

  @override
  String get cardUntitled => 'Untitled';

  @override
  String get nineSectionBig => 'One big';

  @override
  String get nineSectionMedium => 'Three medium';

  @override
  String get nineSectionSmall => 'Five small';

  @override
  String nineProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get nineEmptyHint => 'You can plan up to nine things';

  @override
  String get nineFinishDay => 'Finish the day';

  @override
  String get nineFinishTitle => 'Finish?';

  @override
  String get nineFinishMessage =>
      'All done items will be deleted. This can\'t be undone';

  @override
  String get nineFinishConfirm => 'Finish';

  @override
  String get nineAdd => 'Add a thing';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get inbox => 'Inbox';

  @override
  String get quickNote => 'Quick capture';

  @override
  String get noteHint => 'Capture a thought or task';

  @override
  String get review => 'Review inbox';

  @override
  String get skipNote => 'Skip';

  @override
  String get planDate => 'Schedule';

  @override
  String get plannedNotes => 'Scheduled';

  @override
  String get ideasArchive => 'Ideas archive';

  @override
  String get noteTrash => 'Trash';

  @override
  String get restoreNote => 'Return to inbox';

  @override
  String get emptyNotes => 'Nothing here yet';

  @override
  String get noteError => 'Could not save. Please try again.';

  @override
  String get noteSaved => 'Saved to inbox';

  @override
  String get noteToday => 'Today';

  @override
  String get noteEdit => 'Edit note';
}
