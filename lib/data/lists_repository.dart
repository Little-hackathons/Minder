import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:uuid/uuid.dart';

final listsRepositoryProvider =
    Provider((ref) => ListsRepository(ref.watch(isarProvider)));

/// The list whose window overlaps [window], ignoring [listUid] itself.
/// Windows of different lists must not overlap; touching is fine.
Checklist? findWindowConflict(
  Iterable<Checklist> lists, {
  required String listUid,
  required TimeWindow window,
}) {
  for (final other in lists) {
    if (other.uid == listUid || !other.hasWindow) continue;
    if (TimeWindow(other.windowStart!, other.windowEnd!).overlaps(window)) {
      return other;
    }
  }
  return null;
}

/// Writes for lists and their items. Reads go through the stream providers.
class ListsRepository {
  ListsRepository(this._isar);

  final Isar _isar;
  static const _uuid = Uuid();

  Future<Checklist?> _list(String uid) =>
      _isar.checklists.filter().uidEqualTo(uid).findFirst();

  Future<ChecklistItem?> _item(String uid) =>
      _isar.checklistItems.filter().uidEqualTo(uid).findFirst();

  // ─── Lists ────────────────────────────────────────────────────────────────

  Future<void> rename(String uid, String title) async {
    await _isar.writeTxn(() async {
      final list = await _list(uid);
      if (list == null) return;
      list
        ..title = title
        ..updatedAt = DateTime.now();
      await _isar.checklists.put(list);
    });
  }

  /// Sets or clears (null) the list's window. Returns the list it would
  /// overlap instead of saving, if any.
  Future<Checklist?> setWindow(String uid, TimeWindow? window) async {
    Checklist? conflict;
    await _isar.writeTxn(() async {
      final list = await _list(uid);
      if (list == null) return;
      if (window != null) {
        final all = await _isar.checklists.where().findAll();
        conflict = findWindowConflict(all, listUid: uid, window: window);
        if (conflict != null) return;
      }
      list
        ..windowStart = window?.start
        ..windowEnd = window?.end
        ..updatedAt = DateTime.now();
      await _isar.checklists.put(list);
    });
    return conflict;
  }

  Future<void> delete(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.checklistItems.filter().checklistUidEqualTo(uid).deleteAll();
      await _isar.checklists.filter().uidEqualTo(uid).deleteAll();
    });
  }

  // ─── Items ────────────────────────────────────────────────────────────────

  Future<void> addItem(
    String listUid,
    String title, {
    int? durationSeconds,
    int? entryId,
  }) async {
    final now = DateTime.now();
    await _isar.writeTxn(() async {
      if (entryId != null && await _list(listUid) == null) {
        throw StateError('Missing list');
      }
      await consumeEntry(_isar, entryId);
      final last = await _isar.checklistItems
          .filter()
          .checklistUidEqualTo(listUid)
          .sortByPositionDesc()
          .findFirst();
      await _isar.checklistItems.put(
        ChecklistItem()
          ..uid = _uuid.v4()
          ..checklistUid = listUid
          ..title = title
          ..isCompleted = false
          ..position = (last?.position ?? -1) + 1
          ..durationSeconds = durationSeconds
          ..createdAt = now
          ..updatedAt = now,
      );
    });
  }

  Future<void> setDone(String itemUid, bool done) async {
    await _isar.writeTxn(() async {
      final item = await _item(itemUid);
      if (item == null) return;
      item
        ..isCompleted = done
        ..updatedAt = DateTime.now();
      await _isar.checklistItems.put(item);
    });
  }

  Future<void> updateItem(
    String itemUid, {
    required String title,
    required int? durationSeconds,
  }) async {
    await _isar.writeTxn(() async {
      final item = await _item(itemUid);
      if (item == null) return;
      item
        ..title = title
        ..durationSeconds = durationSeconds
        ..updatedAt = DateTime.now();
      await _isar.checklistItems.put(item);
    });
  }

  Future<void> deleteItem(String itemUid) async {
    await _isar.writeTxn(() async {
      await _isar.checklistItems.filter().uidEqualTo(itemUid).deleteAll();
    });
  }

  /// Puts the open items in [orderedUids] order. Done items keep their
  /// positions in the remaining slots, so «Сбросить список» restores them
  /// where they were.
  Future<void> reorderOpenItems(
    String listUid,
    List<String> orderedUids,
  ) async {
    await _isar.writeTxn(() async {
      final items = await _isar.checklistItems
          .filter()
          .checklistUidEqualTo(listUid)
          .sortByPosition()
          .findAll();
      final byUid = {for (final i in items) i.uid: i};
      final open = orderedUids.map((u) => byUid[u]).whereType<ChecklistItem>();
      final openSlots = items
          .where((i) => !i.isCompleted)
          .map((i) => i.position)
          .toList()
        ..sort();
      final changed = <ChecklistItem>[];
      var k = 0;
      for (final item in open) {
        if (k >= openSlots.length) break;
        if (item.position != openSlots[k]) {
          item.position = openSlots[k];
          changed.add(item);
        }
        k++;
      }
      await _isar.checklistItems.putAll(changed);
    });
  }

  /// «Очистить готовые»: deletes the done items.
  Future<int> clearDone(String listUid) async {
    late int count;
    await _isar.writeTxn(() async {
      count = await _isar.checklistItems
          .filter()
          .checklistUidEqualTo(listUid)
          .isCompletedEqualTo(true)
          .deleteAll();
    });
    return count;
  }

  /// «Сбросить список»: unchecks everything; items return to their places.
  Future<void> reset(String listUid) async {
    await _isar.writeTxn(() async {
      final done = await _isar.checklistItems
          .filter()
          .checklistUidEqualTo(listUid)
          .isCompletedEqualTo(true)
          .findAll();
      final now = DateTime.now();
      for (final item in done) {
        item
          ..isCompleted = false
          ..updatedAt = now;
      }
      await _isar.checklistItems.putAll(done);
    });
  }
}
