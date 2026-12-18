import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/data/inbox_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:uuid/uuid.dart';

export 'package:minder/data/nine_repository.dart';

final matrixRepositoryProvider =
    Provider((ref) => MatrixRepository(ref.watch(isarProvider)));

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
