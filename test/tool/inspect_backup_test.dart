// One-off inspection of a database copy. Not part of the regular suite:
// it only runs when MINDER_DB_DIR points to a folder with a COPY of vasion_db.isar.
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/shared/models/app_models.dart';

void main() {
  final dir = Platform.environment['MINDER_DB_DIR'];
  test('inspect backup', () async {
    await Isar.initializeIsarCore(download: true);
    final db = await Isar.open([
      TagSchema,
      KanbanBoardSchema,
      KanbanColumnSchema,
      KanbanCardSchema,
      ChecklistSchema,
      ChecklistItemSchema,
      EisenhowerTaskSchema,
    ], directory: dir!, name: 'vasion_db', inspector: false);
    final boards = await db.kanbanBoards.where().findAll();
    final cols = await db.kanbanColumns.where().findAll();
    final cards = await db.kanbanCards.where().findAll();
    final lists = await db.checklists.where().findAll();
    final items = await db.checklistItems.where().findAll();
    final tasks = await db.eisenhowerTasks.where().findAll();
    print(
        'tags=${await db.tags.count()} boards=${boards.length} columns=${cols.length} cards=${cards.length}');
    for (final b in boards) {
      final bc = cols.where((c) => c.boardUid == b.uid).toList()
        ..sort((a, c) => a.position.compareTo(c.position));
      print('board pos=${b.position}: ' +
          bc
              .map((c) =>
                  '[${c.position}] "${c.title}" cards=${cards.where((k) => k.columnUid == c.uid).length} done=${cards.where((k) => k.columnUid == c.uid && k.isCompleted).length}')
              .join(' | '));
    }
    print(
        'orphan cards=${cards.where((k) => !cols.any((c) => c.uid == k.columnUid)).length}');
    print(
        'lists=${lists.length} templates=${lists.where((l) => l.isTemplate).length} pinned=${lists.where((l) => l.isPinned).length}');
    print(
        'items=${items.length} subitems=${items.where((i) => i.parentItemUid != null).length} withReminder=${items.where((i) => i.reminderAt != null).length}');
    print(
        'tasks=${tasks.length} done=${tasks.where((t) => t.isCompleted).length} withDesc=${tasks.where((t) => t.description.isNotEmpty).length} withDue=${tasks.where((t) => t.dueDate != null).length} linked=${tasks.where((t) => t.linkedEntityUid != null).length}');
    print(
        'cards with tags=${cards.where((k) => k.tags.isNotEmpty).length} linked=${cards.where((k) => k.linkedEntityUids.isNotEmpty).length}');
    await db.close();
  }, skip: dir == null ? 'MINDER_DB_DIR not set' : false);
}
