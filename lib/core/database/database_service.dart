import 'package:isar/isar.dart';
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

  Future<void> init() async {
    if (_isar != null) return;

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [
        TagSchema,
        KanbanBoardSchema,
        KanbanColumnSchema,
        KanbanCardSchema,
        ChecklistSchema,
        ChecklistItemSchema,
        EisenhowerTaskSchema,
      ],
      directory: dir.path,
      // DO NOT RENAME: the name is the database file on the device.
      // A new name opens an empty database next to the existing data.
      name: 'vasion_db',
      compactOnLaunch: const CompactCondition(
        minFileSize: 8 * 1024 * 1024,
        minBytes: 1 * 1024 * 1024,
        minRatio: 1.2,
      ),
    );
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

  Future<void> deleteColumn(String uid) async {
    await db.writeTxn(() async {
      await db.kanbanCards.filter().columnUidEqualTo(uid).deleteAll();
      await db.kanbanColumns.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteCard(String uid) async {
    await db.writeTxn(() async {
      await db.kanbanCards.filter().uidEqualTo(uid).deleteAll();
    });
  }

  // ─── ЧЕКЛИСТЫ ──────────────────────────────────────────────────────────────

  Future<List<Checklist>> getChecklists({bool templatesOnly = false}) async {
    return db.checklists
        .filter()
        .isTemplateEqualTo(templatesOnly)
        .sortByIsPinnedDesc()
        .thenByUpdatedAtDesc()
        .findAll();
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

  // ─── ГЛОБАЛЬНЫЙ ПОИСК ──────────────────────────────────────────────────────

  Future<Map<String, List<dynamic>>> globalSearch(String query) async {
    final q = query.toLowerCase();

    final cards = await db.kanbanCards
        .filter()
        .titleContains(q, caseSensitive: false)
        .findAll();

    final tasks = await db.eisenhowerTasks
        .filter()
        .titleContains(q, caseSensitive: false)
        .findAll();

    final checklists = await db.checklists
        .filter()
        .titleContains(q, caseSensitive: false)
        .findAll();

    return {
      'cards': cards,
      'tasks': tasks,
      'checklists': checklists,
    };
  }

  // ─── ДАННЫЕ ДЛЯ ЭКРАНА «МОЙ ДЕНЬ» ─────────────────────────────────────────

  Future<Map<String, List<dynamic>>> getTodayData() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekEnd = DateTime(
      todayStart.year,
      todayStart.month,
      todayStart.day + 7,
      23,
      59,
      59,
    );

    final dueSoonCards = await db.kanbanCards
        .filter()
        .isCompletedEqualTo(false)
        .dueDateIsNotNull()
        .dueDateBetween(todayStart, weekEnd)
        .findAll();

    final overdueCards = await db.kanbanCards
        .filter()
        .isCompletedEqualTo(false)
        .dueDateIsNotNull()
        .dueDateLessThan(todayStart)
        .findAll();

    final activeTasks = await db.eisenhowerTasks
        .filter()
        .isCompletedEqualTo(false)
        .quadrantEqualTo(1) // важно+срочно первыми
        .findAll();

    final pinnedChecklists =
        await db.checklists.filter().isPinnedEqualTo(true).findAll();

    return {
      'due_soon': dueSoonCards,
      'overdue': overdueCards,
      'urgent_tasks': activeTasks,
      'checklists': pinnedChecklists,
    };
  }
}
