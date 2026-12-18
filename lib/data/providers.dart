import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/shared/models/app_models.dart';

export 'package:minder/data/inbox_repository.dart';

/// The open database. Overridden in tests with an in-memory copy.
final isarProvider = Provider<Isar>((ref) => DatabaseService.instance.db);

final entriesProvider = StreamProvider((ref) =>
    ref.watch(isarProvider).inboxEntrys.where().watch(fireImmediately: true));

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
