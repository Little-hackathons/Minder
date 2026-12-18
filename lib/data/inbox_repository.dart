import 'package:isar/isar.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:uuid/uuid.dart';

bool pending(InboxEntry entry) =>
    !entry.archived && !entry.trashed && entry.scheduledFor == null;

Future<void> captureEntry(Isar db, String text) async {
  if (text.trim().isEmpty) return;
  await db.writeTxn(() async {
    await db.inboxEntrys.put(InboxEntry()
      ..text = text.trim()
      ..createdAt = DateTime.now());
  });
}

Future<void> changeEntry(
  Isar db,
  InboxEntry original,
  void Function(InboxEntry) update,
) async {
  await db.writeTxn(() async {
    final entry = await db.inboxEntrys.get(original.id);
    if (entry == null) throw StateError('Missing entry');
    update(entry);
    await db.inboxEntrys.put(entry);
  });
}

/// Consume the source inside the destination write transaction. Any failure
/// rolls back both changes, including when a second window already moved it.
Future<void> consumeEntry(Isar db, int? id) async {
  if (id != null && !await db.inboxEntrys.delete(id)) {
    throw StateError('Entry already processed');
  }
}

Future<void> createContainer(
  Isar db,
  bool board,
  String title,
  InboxEntry entry,
) async {
  final now = DateTime.now();
  final uid = const Uuid().v4();
  await db.writeTxn(() async {
    await consumeEntry(db, entry.id);
    if (board) {
      await db.kanbanBoards.put(KanbanBoard()
        ..uid = uid
        ..title = title
        ..position = await db.kanbanBoards.count()
        ..createdAt = now
        ..updatedAt = now);
      await db.kanbanCards.put(KanbanCard()
        ..uid = const Uuid().v4()
        ..boardUid = uid
        ..title = entry.text
        ..description = ''
        ..position = 0
        ..priority = 0
        ..createdAt = now
        ..updatedAt = now);
    } else {
      await db.checklists.put(Checklist()
        ..uid = uid
        ..title = title
        ..position = await db.checklists.count()
        ..createdAt = now
        ..updatedAt = now);
      await db.checklistItems.put(ChecklistItem()
        ..uid = const Uuid().v4()
        ..checklistUid = uid
        ..title = entry.text
        ..position = 0
        ..isCompleted = false
        ..createdAt = now
        ..updatedAt = now);
    }
  });
}
