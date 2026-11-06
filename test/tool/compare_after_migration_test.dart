// ignore_for_file: avoid_print

// Compares a database pulled from the phone AFTER the migration with the
// backup taken right BEFORE it. Works on copies; the files are not modified.
//   MINDER_BEFORE=before.isar MINDER_AFTER=after.isar flutter test test/tool/compare_after_migration_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:minder/shared/models/app_models.dart';

Future<Isar> _openCopy(String file, String tag) async {
  final dir = await Directory.systemTemp.createTemp('minder_$tag');
  await File(file).copy('${dir.path}/${DatabaseService.name}.isar');
  return Isar.open(
    DatabaseService.schemas,
    directory: dir.path,
    name: DatabaseService.name,
  );
}

void main() {
  final before = Platform.environment['MINDER_BEFORE'];
  final after = Platform.environment['MINDER_AFTER'];

  test('phone database after migration matches the backup before it', () async {
    await Isar.initializeIsarCore(download: true);
    // Isar opens one instance per name, so open and read them one at a time.
    final old = await _openCopy(before!, 'before_');
    final oldColumns = await old.kanbanColumns.where().findAll();
    final oldCards = await old.kanbanCards.where().findAll();
    final oldItems = await old.checklistItems.where().findAll();
    final oldLists = await old.checklists.where().findAll();
    final oldTasks = await old.eisenhowerTasks.where().findAll();
    final oldBoards = await old.kanbanBoards.where().findAll();
    await old.close(deleteFromDisk: true);

    final now = await _openCopy(after!, 'after_');
    final settings = await now.appSettings.get(AppSettings.singletonId);
    expect(settings!.schemaVersion, Migrations.currentVersion);

    final plan = planKanbanMigration(columns: oldColumns, cards: oldCards);
    final cards = {
      for (final c in await now.kanbanCards.where().findAll()) c.uid: c,
    };
    expect(cards.length, oldCards.length);
    for (final o in oldCards) {
      final c = cards[o.uid]!;
      expect(c.title, o.title);
      expect(c.description, o.description);
      expect(c.priority, o.priority);
      expect(c.dueDate, o.dueDate);
      expect(c.boardUid, o.boardUid);
      expect(c.status, plan[o.id]!.status);
    }
    expect(await now.kanbanBoards.count(), oldBoards.length);
    expect(await now.checklists.count(), oldLists.length);
    expect(await now.eisenhowerTasks.count(), oldTasks.length);
    final items = {
      for (final i in await now.checklistItems.where().findAll()) i.uid: i,
    };
    expect(items.length, oldItems.length);
    for (final o in oldItems) {
      expect(items[o.uid]!.title, o.title);
      expect(items[o.uid]!.isCompleted, o.isCompleted);
    }
    final tasks = {
      for (final t in await now.eisenhowerTasks.where().findAll()) t.uid: t,
    };
    for (final o in oldTasks) {
      expect(tasks[o.uid]!.title, o.title);
      expect(tasks[o.uid]!.quadrant, o.quadrant);
      expect(tasks[o.uid]!.isCompleted, o.isCompleted);
    }
    print('OK: v${settings.schemaVersion}, boards ${oldBoards.length}, '
        'cards ${cards.length}, lists ${oldLists.length}, '
        'items ${items.length}, tasks ${tasks.length}');
    await now.close(deleteFromDisk: true);
  }, skip: before == null || after == null ? 'files not set' : false);
}
