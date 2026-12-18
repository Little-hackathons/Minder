import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:uuid/uuid.dart';

final kanbanRepositoryProvider =
    Provider((ref) => KanbanRepository(ref.watch(isarProvider)));

/// Writes for boards and cards. Reads go through the stream providers.
class KanbanRepository {
  KanbanRepository(this._isar);

  final Isar _isar;
  static const _uuid = Uuid();

  Future<KanbanCard?> _card(String uid) =>
      _isar.kanbanCards.filter().uidEqualTo(uid).findFirst();

  Future<List<KanbanCard>> _column(String boardUid, CardStatus status) =>
      _isar.kanbanCards
          .filter()
          .boardUidEqualTo(boardUid)
          .statusEqualTo(status)
          .sortByPosition()
          .findAll();

  Future<void> deleteBoard(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.kanbanCards.filter().boardUidEqualTo(uid).deleteAll();
      await _isar.kanbanBoards.filter().uidEqualTo(uid).deleteAll();
    });
  }

  /// New empty card at the end of «Не начаты». Returns its uid.
  Future<String> addCard(String boardUid,
      {String title = '', int? entryId}) async {
    final now = DateTime.now();
    final uid = _uuid.v4();
    await _isar.writeTxn(() async {
      if (entryId != null &&
          await _isar.kanbanBoards.filter().uidEqualTo(boardUid).findFirst() ==
              null) {
        throw StateError('Missing board');
      }
      await consumeEntry(_isar, entryId);
      final column = await _column(boardUid, CardStatus.notStarted);
      await _isar.kanbanCards.put(
        KanbanCard()
          ..uid = uid
          ..boardUid = boardUid
          ..title = title
          ..description = ''
          ..position = column.isEmpty ? 0 : column.last.position + 1
          ..priority = 0
          ..status = CardStatus.notStarted
          ..createdAt = now
          ..updatedAt = now,
      );
    });
    return uid;
  }

  Future<void> updateCard(
    String uid, {
    String? title,
    String? description,
    int? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async {
    await _isar.writeTxn(() async {
      final card = await _card(uid);
      if (card == null) return;
      if (title != null) card.title = title;
      if (description != null) card.description = description;
      if (priority != null) card.priority = priority;
      if (dueDate != null) card.dueDate = dueDate;
      if (clearDueDate) card.dueDate = null;
      card.updatedAt = DateTime.now();
      await _isar.kanbanCards.put(card);
    });
  }

  Future<void> deleteCard(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.kanbanCards.filter().uidEqualTo(uid).deleteAll();
    });
  }

  /// Moves a card to [status] at [index] (0 = top), renumbering both
  /// columns. «Выполнено» is the done state.
  Future<void> moveCard(String uid, CardStatus status, int index) async {
    await _isar.writeTxn(() async {
      final card = await _card(uid);
      if (card == null) return;
      final from = card.status;
      final target = (await _column(card.boardUid, status))
          .where((c) => c.uid != uid)
          .toList();
      final at = index.clamp(0, target.length);
      target.insert(at, card);
      card
        ..status = status
        ..updatedAt = DateTime.now();
      for (var i = 0; i < target.length; i++) {
        target[i].position = i;
      }
      final changed = [...target];
      if (from != status) {
        final source = (await _column(card.boardUid, from))
            .where((c) => c.uid != uid)
            .toList();
        for (var i = 0; i < source.length; i++) {
          source[i].position = i;
        }
        changed.addAll(source);
      }
      await _isar.kanbanCards.putAll(changed);
    });
  }
}
