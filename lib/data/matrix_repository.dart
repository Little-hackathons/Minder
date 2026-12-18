import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:uuid/uuid.dart';

final matrixRepositoryProvider =
    Provider((ref) => MatrixRepository(ref.watch(isarProvider)));

final nineRepositoryProvider =
    Provider((ref) => NineRepository(ref.watch(isarProvider)));

/// Uids of matrix tasks that are «в работе» (sent to «Девять дел»).
final inWorkTaskUidsProvider = Provider<Set<String>>((ref) {
  final things = ref.watch(nineThingsProvider).valueOrNull ?? const [];
  return {
    for (final t in things)
      if (t.eisenhowerTaskUid != null) t.eisenhowerTaskUid!,
  };
});

/// Tasks of one quadrant in display order: open first (by position), done
/// at the bottom (most recently finished last).
List<EisenhowerTask> quadrantTasks(
  Iterable<EisenhowerTask> all,
  Quadrant quadrant,
) {
  final list = all.where((t) => t.quadrant == quadrant.id).toList()
    ..sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (a.isCompleted) return a.updatedAt.compareTo(b.updatedAt);
      return a.position.compareTo(b.position);
    });
  return list;
}

/// Free «Девять дел» slots of [size].
int freeSlots(Iterable<NineThing> things, NineSize size) =>
    size.slots - things.where((t) => t.size == size).length;

class MatrixRepository {
  MatrixRepository(this._isar);

  final Isar _isar;
  static const _uuid = Uuid();

  Future<EisenhowerTask?> _task(String uid) =>
      _isar.eisenhowerTasks.filter().uidEqualTo(uid).findFirst();

  Future<void> add(Quadrant quadrant, String title, {int? entryId}) async {
    final now = DateTime.now();
    await _isar.writeTxn(() async {
      await consumeEntry(_isar, entryId);
      final last = await _isar.eisenhowerTasks
          .filter()
          .quadrantEqualTo(quadrant.id)
          .sortByPositionDesc()
          .findFirst();
      await _isar.eisenhowerTasks.put(
        EisenhowerTask()
          ..uid = _uuid.v4()
          ..title = title
          ..quadrant = quadrant.id
          ..isCompleted = false
          ..position = (last?.position ?? -1) + 1
          ..createdAt = now
          ..updatedAt = now,
      );
    });
  }

  /// Checks a task off. Tasks in work are closed from «Девять дел», so this
  /// does nothing for them.
  Future<void> setDone(String uid, bool done) async {
    await _isar.writeTxn(() async {
      final task = await _task(uid);
      if (task == null) return;
      final inWork =
          await _isar.nineThings.filter().eisenhowerTaskUidEqualTo(uid).count();
      if (inWork > 0) return;
      task
        ..isCompleted = done
        ..updatedAt = DateTime.now();
      await _isar.eisenhowerTasks.put(task);
    });
  }

  Future<void> move(String uid, Quadrant to) async {
    await _isar.writeTxn(() async {
      final task = await _task(uid);
      if (task == null || task.quadrant == to.id) return;
      final last = await _isar.eisenhowerTasks
          .filter()
          .quadrantEqualTo(to.id)
          .sortByPositionDesc()
          .findFirst();
      task
        ..quadrant = to.id
        ..position = (last?.position ?? -1) + 1
        ..updatedAt = DateTime.now();
      await _isar.eisenhowerTasks.put(task);
    });
  }

  /// Deletes the task and, if it is in work, its «Девять дел» item: the two
  /// are one thing.
  Future<void> delete(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.nineThings.filter().eisenhowerTaskUidEqualTo(uid).deleteAll();
      await _isar.eisenhowerTasks.filter().uidEqualTo(uid).deleteAll();
    });
  }
}

/// Thrown when a «Девять дел» size has no free slot.
class NoFreeSlotException implements Exception {
  const NoFreeSlotException(this.size);
  final NineSize size;
}

class NineRepository {
  NineRepository(this._isar);

  final Isar _isar;
  static const _uuid = Uuid();

  Future<NineThing?> _thing(String uid) =>
      _isar.nineThings.filter().uidEqualTo(uid).findFirst();

  /// Adds an item, optionally linked to a matrix task («Перенос в 9 дел»).
  /// Throws [NoFreeSlotException] when the size is full.
  Future<void> add({
    required String title,
    required NineSize size,
    required int durationSeconds,
    String? taskUid,
    int? entryId,
  }) async {
    final now = DateTime.now();
    await _isar.writeTxn(() async {
      await consumeEntry(_isar, entryId);
      final same = await _isar.nineThings.filter().sizeEqualTo(size).findAll();
      if (same.length >= size.slots) throw NoFreeSlotException(size);
      if (taskUid != null) {
        // A task can be in work only once.
        final already = await _isar.nineThings
            .filter()
            .eisenhowerTaskUidEqualTo(taskUid)
            .count();
        if (already > 0) return;
      }
      final last =
          same.fold<int>(-1, (m, t) => t.position > m ? t.position : m);
      await _isar.nineThings.put(
        NineThing()
          ..uid = _uuid.v4()
          ..title = title
          ..size = size
          ..durationSeconds = durationSeconds
          ..position = last + 1
          ..eisenhowerTaskUid = taskUid
          ..createdAt = now
          ..updatedAt = now,
      );
    });
  }

  /// Edits an item. Moving it to a full size throws [NoFreeSlotException].
  Future<void> update(
    String uid, {
    required String title,
    required NineSize size,
    required int durationSeconds,
  }) async {
    await _isar.writeTxn(() async {
      final thing = await _thing(uid);
      if (thing == null) return;
      if (thing.size != size) {
        final same =
            await _isar.nineThings.filter().sizeEqualTo(size).findAll();
        if (same.length >= size.slots) throw NoFreeSlotException(size);
        thing
          ..size = size
          ..position =
              same.fold<int>(-1, (m, t) => t.position > m ? t.position : m) + 1;
      }
      thing
        ..title = title
        ..durationSeconds = durationSeconds
        ..updatedAt = DateTime.now();
      await _isar.nineThings.put(thing);
      await _syncTaskTitle(thing);
    });
  }

  /// Checks an item off; its matrix task follows.
  Future<void> setDone(String uid, bool done) async {
    await _isar.writeTxn(() async {
      final thing = await _thing(uid);
      if (thing == null) return;
      final now = DateTime.now();
      thing
        ..isCompleted = done
        ..updatedAt = now;
      await _isar.nineThings.put(thing);
      final task = await _linkedTask(thing);
      if (task != null) {
        task
          ..isCompleted = done
          ..updatedAt = now;
        await _isar.eisenhowerTasks.put(task);
      }
    });
  }

  /// Removes an item. Its matrix task stays in its quadrant, active again.
  Future<void> delete(String uid) async {
    await _isar.writeTxn(() async {
      final thing = await _thing(uid);
      if (thing == null) return;
      final task = await _linkedTask(thing);
      if (task != null) {
        task
          ..isCompleted = false
          ..updatedAt = DateTime.now();
        await _isar.eisenhowerTasks.put(task);
      }
      await _isar.nineThings.delete(thing.id);
    });
  }

  /// «Завершить день»: deletes done items together with their matrix tasks.
  /// Open items stay. Returns how many items were removed.
  Future<int> finishDay() async {
    late int count;
    await _isar.writeTxn(() async {
      final done =
          await _isar.nineThings.filter().isCompletedEqualTo(true).findAll();
      final taskUids =
          done.map((t) => t.eisenhowerTaskUid).whereType<String>().toList();
      for (final uid in taskUids) {
        await _isar.eisenhowerTasks.filter().uidEqualTo(uid).deleteAll();
      }
      count = await _isar.nineThings.deleteAll(done.map((t) => t.id).toList());
    });
    return count;
  }

  Future<EisenhowerTask?> _linkedTask(NineThing thing) async {
    final uid = thing.eisenhowerTaskUid;
    if (uid == null) return null;
    return _isar.eisenhowerTasks.filter().uidEqualTo(uid).findFirst();
  }

  Future<void> _syncTaskTitle(NineThing thing) async {
    final task = await _linkedTask(thing);
    if (task == null || task.title == thing.title) return;
    task
      ..title = thing.title
      ..updatedAt = DateTime.now();
    await _isar.eisenhowerTasks.put(task);
  }
}
