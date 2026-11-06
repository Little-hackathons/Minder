import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:minder/shared/models/app_models.dart';

KanbanColumn _column(String uid, String board, int position, String title) =>
    KanbanColumn()
      ..uid = uid
      ..boardUid = board
      ..title = title
      ..position = position
      ..colorValue = 0
      ..createdAt = DateTime(2026)
      ..updatedAt = DateTime(2026)
      ..syncVersion = 1;

int _nextId = 1;

KanbanCard _card(
  String column,
  String board,
  int position, {
  bool done = false,
  String? title,
}) =>
    KanbanCard()
      ..id = _nextId++
      ..uid = 'card-$_nextId'
      ..columnUid = column
      ..boardUid = board
      ..title = title ?? 'card'
      ..description = ''
      ..position = position
      ..priority = 0
      ..colorValue = 0
      ..isCompleted = done
      ..createdAt = DateTime(2026)
      ..updatedAt = DateTime(2026)
      ..syncVersion = 1;

void main() {
  group('legacyCardStatus', () {
    test('completed cards go to done wherever they are', () {
      expect(
        legacyCardStatus(isCompleted: true, columnIndex: 0, columnTitle: 'A'),
        CardStatus.done,
      );
    });

    test('the «Готово» column counts as done even if not completed', () {
      expect(
        legacyCardStatus(
          isCompleted: false,
          columnIndex: 2,
          columnTitle: ' Готово ',
        ),
        CardStatus.done,
      );
    });

    test('first column → not started, others → in progress', () {
      expect(
        legacyCardStatus(
          isCompleted: false,
          columnIndex: 0,
          columnTitle: 'К выполнению',
        ),
        CardStatus.notStarted,
      );
      expect(
        legacyCardStatus(
          isCompleted: false,
          columnIndex: 1,
          columnTitle: 'В процессе',
        ),
        CardStatus.inProgress,
      );
      expect(
        legacyCardStatus(
          isCompleted: false,
          columnIndex: 3,
          columnTitle: 'Моя колонка',
        ),
        CardStatus.inProgress,
      );
    });

    test('a card without a column is not started', () {
      expect(
        legacyCardStatus(
          isCompleted: false,
          columnIndex: null,
          columnTitle: null,
        ),
        CardStatus.notStarted,
      );
    });
  });

  group('planKanbanMigration', () {
    test('keeps the old order inside each status and board', () {
      final columns = [
        _column('b1-c2', 'b1', 2, 'Готово'),
        _column('b1-c0', 'b1', 0, 'К выполнению'),
        _column('b1-c1', 'b1', 1, 'В процессе'),
        _column('b1-c3', 'b1', 3, 'Своя'),
        _column('b2-c0', 'b2', 0, 'К выполнению'),
      ];
      final inProgressLate = _card('b1-c3', 'b1', 0);
      final inProgressEarly1 = _card('b1-c1', 'b1', 1);
      final inProgressEarly0 = _card('b1-c1', 'b1', 0);
      final todo = _card('b1-c0', 'b1', 0);
      final doneInTodo = _card('b1-c0', 'b1', 1, done: true);
      final doneColumn = _card('b1-c2', 'b1', 0);
      final otherBoard = _card('b2-c0', 'b2', 5);

      final plan = planKanbanMigration(
        columns: columns,
        cards: [
          inProgressLate,
          inProgressEarly1,
          inProgressEarly0,
          todo,
          doneInTodo,
          doneColumn,
          otherBoard,
        ],
      );

      expect(plan[todo.id], (status: CardStatus.notStarted, position: 0));
      expect(plan[otherBoard.id], (status: CardStatus.notStarted, position: 0));
      expect(
        plan[inProgressEarly0.id],
        (status: CardStatus.inProgress, position: 0),
      );
      expect(
        plan[inProgressEarly1.id],
        (status: CardStatus.inProgress, position: 1),
      );
      expect(
        plan[inProgressLate.id],
        (status: CardStatus.inProgress, position: 2),
      );
      // The completed card from the first column comes before the cards of
      // the later «Готово» column.
      expect(plan[doneInTodo.id], (status: CardStatus.done, position: 0));
      expect(plan[doneColumn.id], (status: CardStatus.done, position: 1));
    });
  });

  group('Migrations.run on a real Isar database', () {
    late Directory dir;
    late Isar isar;

    setUpAll(() async {
      await Isar.initializeIsarCore(download: true);
    });

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('minder_migration_');
      isar = await DatabaseService.open(dir.path);
    });

    tearDown(() async {
      await isar.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    });

    Future<void> seedOldData() async {
      final now = DateTime(2026, 11, 6);
      await isar.writeTxn(() async {
        await isar.kanbanBoards.put(
          KanbanBoard()
            ..uid = 'b1'
            ..title = 'Книги'
            ..colorValue = 0
            ..position = 0
            ..createdAt = now
            ..updatedAt = now
            ..syncVersion = 1,
        );
        await isar.kanbanColumns.putAll([
          _column('c0', 'b1', 0, 'К выполнению'),
          _column('c1', 'b1', 1, 'В процессе'),
          _column('c2', 'b1', 2, 'Готово'),
        ]);
        await isar.kanbanCards.putAll([
          _card('c0', 'b1', 0)..id = Isar.autoIncrement,
          _card('c0', 'b1', 1)..id = Isar.autoIncrement,
          _card('c1', 'b1', 0)..id = Isar.autoIncrement,
          _card('c2', 'b1', 0, done: true)..id = Isar.autoIncrement,
        ]);
        await isar.checklists.put(
          Checklist()
            ..uid = 'l1'
            ..title = 'Утренний'
            ..colorValue = 0
            ..isTemplate = false
            ..isPinned = true
            ..createdAt = now
            ..updatedAt = now
            ..syncVersion = 1,
        );
        ChecklistItem item(String uid, int position, {String? parent}) =>
            ChecklistItem()
              ..uid = uid
              ..checklistUid = 'l1'
              ..parentItemUid = parent
              ..title = uid
              ..isCompleted = false
              ..position = position
              ..createdAt = now
              ..updatedAt = now
              ..syncVersion = 1;
        await isar.checklistItems.putAll([
          item('a', 0),
          item('a1', 0, parent: 'a'),
          item('b', 1),
        ]);
      });
    }

    test('migrates once, keeps every record and backs up first', () async {
      await seedOldData();
      final backupDir = '${dir.path}/backups';

      final report = await Migrations.run(isar, backupDir: backupDir);

      expect(report, isNotNull);
      expect(report!.fromVersion, 0);
      expect(report.toVersion, Migrations.currentVersion);
      expect(File(report.backupPath!).existsSync(), isTrue);

      final cards = await isar.kanbanCards.where().findAll();
      expect(cards, hasLength(4));
      expect(
        cards.where((c) => c.status == CardStatus.notStarted),
        hasLength(2),
      );
      expect(
        cards.where((c) => c.status == CardStatus.inProgress),
        hasLength(1),
      );
      final done = cards.where((c) => c.status == CardStatus.done).toList();
      expect(done, hasLength(1));
      expect(done.single.isCompleted, isTrue);

      final items = await isar.checklistItems
          .where()
          .findAll()
          .then((l) => l..sort((a, b) => a.position.compareTo(b.position)));
      expect(items.map((i) => i.parentItemUid), everyElement(isNull));
      expect(items.map((i) => i.position), [0, 1, 2]);
      expect(report.flattenedItems, 1);

      final settings = await isar.appSettings.get(AppSettings.singletonId);
      expect(settings!.schemaVersion, Migrations.currentVersion);

      // Second launch: nothing to do, no second backup.
      expect(await Migrations.run(isar, backupDir: backupDir), isNull);
      expect(Directory(backupDir).listSync(), hasLength(1));
    });

    test('a fresh install only records the version, no backup', () async {
      final backupDir = '${dir.path}/backups';
      final report = await Migrations.run(isar, backupDir: backupDir);
      expect(report!.backupPath, isNull);
      expect(Directory(backupDir).existsSync(), isFalse);
      final settings = await isar.appSettings.get(AppSettings.singletonId);
      expect(settings!.schemaVersion, Migrations.currentVersion);
    });
  });
}
