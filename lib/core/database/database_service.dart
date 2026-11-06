import 'dart:io';

import 'package:isar/isar.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:minder/shared/models/app_models.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Isar? _isar;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Isar get db {
    if (_isar == null) throw Exception('Database not initialized');
    return _isar!;
  }

  /// Every collection of the app database.
  static const schemas = [
    TagSchema,
    KanbanBoardSchema,
    KanbanColumnSchema,
    KanbanCardSchema,
    ChecklistSchema,
    ChecklistItemSchema,
    EisenhowerTaskSchema,
    NineThingSchema,
    AppSettingsSchema,
  ];

  // DO NOT RENAME: the name is the database file on the device.
  // A new name opens an empty database next to the existing data.
  static const name = 'vasion_db';

  /// Opens the database in [directory] (also used by tests on a copy).
  static Future<Isar> open(String directory) {
    return Isar.open(
      schemas,
      directory: directory,
      name: name,
      compactOnLaunch: const CompactCondition(
        minFileSize: 8 * 1024 * 1024,
        minBytes: 1 * 1024 * 1024,
        minRatio: 1.2,
      ),
    );
  }

  Future<void> init() async {
    if (_isar != null) return;

    final dir = await getApplicationDocumentsDirectory();
    final isar = await open(dir.path);
    // Runs once per schema version; backs the database up first.
    await Migrations.run(
      isar,
      backupDir: '${dir.path}${Platform.pathSeparator}backups',
    );
    _isar = isar;
  }

  // ─── КАНБАН ────────────────────────────────────────────────────────────────

  Future<List<KanbanBoard>> getBoards() async {
    return db.kanbanBoards.where().sortByPosition().findAll();
  }

  Future<List<KanbanColumn>> getColumns(String boardUid) async {
    return db.kanbanColumns
        .filter()
        .boardUidEqualTo(boardUid)
        .sortByPosition()
        .findAll();
  }

  Future<List<KanbanCard>> getCards(String columnUid) async {
    return db.kanbanCards
        .filter()
        .columnUidEqualTo(columnUid)
        .sortByPosition()
        .findAll();
  }

  Future<KanbanBoard> saveBoard(KanbanBoard board) async {
    await db.writeTxn(() async {
      await db.kanbanBoards.put(board);
    });
    return board;
  }

  Future<KanbanColumn> saveColumn(KanbanColumn column) async {
    await db.writeTxn(() async {
      await db.kanbanColumns.put(column);
    });
    return column;
  }

  Future<KanbanCard> saveCard(KanbanCard card) async {
    await db.writeTxn(() async {
      await db.kanbanCards.put(card);
    });
    return card;
  }

  Future<void> deleteBoard(String uid) async {
    await db.writeTxn(() async {
      await db.kanbanCards.filter().boardUidEqualTo(uid).deleteAll();
      await db.kanbanColumns.filter().boardUidEqualTo(uid).deleteAll();
      await db.kanbanBoards.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteCard(String uid) async {
    await db.writeTxn(() async {
      await db.kanbanCards.filter().uidEqualTo(uid).deleteAll();
    });
  }

  // ─── ЧЕКЛИСТЫ ──────────────────────────────────────────────────────────────

  Future<List<Checklist>> getChecklists() async {
    return db.checklists.where().sortByUpdatedAtDesc().findAll();
  }

  Future<List<ChecklistItem>> getChecklistItems(String checklistUid) async {
    return db.checklistItems
        .filter()
        .checklistUidEqualTo(checklistUid)
        .sortByPosition()
        .findAll();
  }

  Future<Checklist> saveChecklist(Checklist checklist) async {
    await db.writeTxn(() async {
      await db.checklists.put(checklist);
    });
    return checklist;
  }

  Future<ChecklistItem> saveChecklistItem(ChecklistItem item) async {
    await db.writeTxn(() async {
      await db.checklistItems.put(item);
    });
    return item;
  }

  Future<void> deleteChecklistItem(String uid) async {
    await db.writeTxn(() async {
      await db.checklistItems.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteChecklist(String uid) async {
    await db.writeTxn(() async {
      await db.checklists.filter().uidEqualTo(uid).deleteAll();
      await db.checklistItems.filter().checklistUidEqualTo(uid).deleteAll();
    });
  }

  // ─── МАТРИЦА ЭЙЗЕНХАУЭРА ───────────────────────────────────────────────────

  Future<List<EisenhowerTask>> getTasksByQuadrant(int quadrant) async {
    return db.eisenhowerTasks
        .filter()
        .quadrantEqualTo(quadrant)
        .sortByPosition()
        .findAll();
  }

  Future<List<EisenhowerTask>> getAllTasks() async {
    return db.eisenhowerTasks.where().sortByQuadrant().findAll();
  }

  Future<EisenhowerTask> saveTask(EisenhowerTask task) async {
    await db.writeTxn(() async {
      await db.eisenhowerTasks.put(task);
    });
    return task;
  }

  Future<void> deleteTask(String uid) async {
    await db.writeTxn(() async {
      await db.eisenhowerTasks.filter().uidEqualTo(uid).deleteAll();
    });
  }
}
