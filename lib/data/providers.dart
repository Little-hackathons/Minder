import 'dart:async';
import 'package:uuid/uuid.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/shared/models/app_models.dart';

/// The open database. Overridden in tests with an in-memory copy.
final isarProvider = Provider<Isar>((ref) => DatabaseService.instance.db);

final entriesProvider = StreamProvider((ref) =>
    ref.watch(isarProvider).inboxEntrys.where().watch(fireImmediately: true));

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

/// Consume the source inside the destination write transaction. Any failure
/// rolls back both changes, including when a second window already moved it.
Future<void> consumeEntry(Isar db, int? id) async {
  if (id != null && !await db.inboxEntrys.delete(id)) {
    throw StateError('Entry already processed');
  }
}

Future<void> createContainer(
    Isar db, bool board, String title, InboxEntry entry) async {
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

/// Emits the current time now and then at the start of every minute, so
/// time-dependent widgets (the active list window) update on their own.
final clockProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  Timer? timer;

  void schedule() {
    final now = DateTime.now();
    controller.add(now);
    final next = DateTime(now.year, now.month, now.day, now.hour, now.minute)
        .add(const Duration(minutes: 1));
    timer = Timer(next.difference(now), schedule);
  }

  schedule();
  ref.onDispose(() {
    timer?.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Live query helper: the collection's current content, then every change.
Stream<List<T>> _watch<T>(Query<T> query) => query.watch(fireImmediately: true);

// ─── Settings ────────────────────────────────────────────────────────────────

final settingsProvider = StreamProvider<AppSettings>((ref) {
  final isar = ref.watch(isarProvider);
  return isar.appSettings
      .watchObject(AppSettings.singletonId, fireImmediately: true)
      .map((s) => s ?? AppSettings());
});

// ─── Nine things ─────────────────────────────────────────────────────────────

final nineThingsProvider = StreamProvider<List<NineThing>>((ref) {
  final isar = ref.watch(isarProvider);
  return _watch(isar.nineThings.where().sortByPosition().build());
});

// ─── Lists ───────────────────────────────────────────────────────────────────

final checklistsProvider = StreamProvider<List<Checklist>>((ref) {
  final isar = ref.watch(isarProvider);
  return _watch(
    isar.checklists.where().sortByPosition().thenByCreatedAt().build(),
  );
});

final checklistItemsProvider =
    StreamProvider.family<List<ChecklistItem>, String>((ref, listUid) {
  final isar = ref.watch(isarProvider);
  return _watch(
    isar.checklistItems
        .filter()
        .checklistUidEqualTo(listUid)
        .sortByPosition()
        .build(),
  );
});

// ─── Matrix ──────────────────────────────────────────────────────────────────

final matrixTasksProvider = StreamProvider<List<EisenhowerTask>>((ref) {
  final isar = ref.watch(isarProvider);
  return _watch(
    isar.eisenhowerTasks.where().sortByQuadrant().thenByPosition().build(),
  );
});

// ─── Kanban ──────────────────────────────────────────────────────────────────

final boardsProvider = StreamProvider<List<KanbanBoard>>((ref) {
  final isar = ref.watch(isarProvider);
  return _watch(isar.kanbanBoards.where().sortByPosition().build());
});

final allCardsProvider = StreamProvider<List<KanbanCard>>((ref) {
  final isar = ref.watch(isarProvider);
  return _watch(isar.kanbanCards.where().build());
});

final boardCardsProvider =
    StreamProvider.family<List<KanbanCard>, String>((ref, boardUid) {
  final isar = ref.watch(isarProvider);
  return _watch(
    isar.kanbanCards
        .filter()
        .boardUidEqualTo(boardUid)
        .sortByPosition()
        .build(),
  );
});
