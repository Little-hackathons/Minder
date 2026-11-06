// ignore_for_file: avoid_print

// Runs the real migration on a COPY of a database backup and checks that no
// record is lost or changed beyond what the migration is meant to change.
// Only runs when MINDER_BACKUP points to a backup .isar file:
//   MINDER_BACKUP=C:/Projects/minder_backups/x.isar flutter test test/tool/migrate_backup_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:minder/shared/models/app_models.dart';

void main() {
  final backup = Platform.environment['MINDER_BACKUP'];

  test('migration on a copy of the backup', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('minder_backup_copy_');
    final original = File(backup!);
    final originalBytes = await original.readAsBytes();
    await original.copy('${dir.path}/${DatabaseService.name}.isar');

    final isar = await DatabaseService.open(dir.path);

    // Snapshot before.
    final boards = await isar.kanbanBoards.where().findAll();
    final columns = await isar.kanbanColumns.where().findAll();
    final cardsBefore = {
      for (final c in await isar.kanbanCards.where().findAll())
        c.uid: (
          title: c.title,
          description: c.description,
          board: c.boardUid,
          priority: c.priority,
          due: c.dueDate,
          completed: c.isCompleted,
          column: columns
              .where((col) => col.uid == c.columnUid)
              .map((col) => col.title)
              .firstOrNull,
        ),
    };
    final itemsBefore = {
      for (final i in await isar.checklistItems.where().findAll())
        i.uid: (title: i.title, list: i.checklistUid, done: i.isCompleted),
    };
    final listsBefore = {
      for (final l in await isar.checklists.where().findAll()) l.uid: l.title,
    };
    final tasksBefore = {
      for (final t in await isar.eisenhowerTasks.where().findAll())
        t.uid: (title: t.title, q: t.quadrant, done: t.isCompleted),
    };

    final report = await Migrations.run(
      isar,
      backupDir: '${dir.path}/backups',
    );
    print(report);

    // Every card survives with its content; only status/position change.
    final cardsAfter = await isar.kanbanCards.where().findAll();
    expect(cardsAfter.length, cardsBefore.length);
    for (final card in cardsAfter) {
      final before = cardsBefore[card.uid]!;
      expect(card.title, before.title);
      expect(card.description, before.description);
      expect(card.boardUid, before.board);
      expect(card.priority, before.priority);
      expect(card.dueDate, before.due);
      expect(
        card.status,
        legacyCardStatus(
          isCompleted: before.completed,
          columnIndex: before.column == null
              ? null
              : (columns.where((c) => c.boardUid == card.boardUid).toList()
                    ..sort((a, b) => a.position.compareTo(b.position)))
                  .indexWhere((c) => c.title == before.column),
          columnTitle: before.column,
        ),
      );
      expect(card.isCompleted, card.status == CardStatus.done);
    }

    // Positions inside each (board, status) are 0..n-1.
    for (final board in boards) {
      for (final status in CardStatus.values) {
        final positions = cardsAfter
            .where((c) => c.boardUid == board.uid && c.status == status)
            .map((c) => c.position)
            .toList()
          ..sort();
        expect(positions, List.generate(positions.length, (i) => i));
        print('board "${board.title}": ${status.name} = ${positions.length}');
      }
    }

    // Lists, items and matrix tasks are untouched.
    final itemsAfter = await isar.checklistItems.where().findAll();
    expect(itemsAfter.length, itemsBefore.length);
    for (final i in itemsAfter) {
      expect(
        (title: i.title, list: i.checklistUid, done: i.isCompleted),
        itemsBefore[i.uid],
      );
      expect(i.parentItemUid, isNull);
    }
    final listsAfter = await isar.checklists.where().findAll();
    expect({for (final l in listsAfter) l.uid: l.title}, listsBefore);
    final tasksAfter = await isar.eisenhowerTasks.where().findAll();
    expect(
      {
        for (final t in tasksAfter)
          t.uid: (title: t.title, q: t.quadrant, done: t.isCompleted),
      },
      tasksBefore,
    );

    // The real backup file itself was never modified.
    expect(await original.readAsBytes(), originalBytes);

    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  }, skip: backup == null ? 'MINDER_BACKUP not set' : false);
}
