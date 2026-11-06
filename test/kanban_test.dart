import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/theme/app_colors.dart';
import 'package:minder/data/kanban_repository.dart';
import 'package:minder/shared/models/app_models.dart';

import 'helpers.dart';

final _now = DateTime(2026, 11, 6, 15);

KanbanCard _card({
  CardStatus status = CardStatus.notStarted,
  int priority = 0,
  DateTime? due,
}) =>
    KanbanCard()
      ..uid = 'c${DateTime.now().microsecondsSinceEpoch}'
      ..boardUid = 'b'
      ..columnUid = ''
      ..title = 't'
      ..description = ''
      ..position = 0
      ..priority = priority
      ..colorValue = 0
      ..dueDate = due
      ..status = status
      ..isCompleted = status == CardStatus.done
      ..createdAt = _now
      ..updatedAt = _now
      ..syncVersion = 1;

void main() {
  group('boardLabel', () {
    final today = DateTime(2026, 11, 6);
    final tomorrow = DateTime(2026, 11, 7);
    final later = DateTime(2026, 11, 20);
    final yesterday = DateTime(2026, 11, 5);

    test('no cards means no problems', () {
      expect(boardLabel([], _now), BoardLabel.noProblems);
    });

    test('an overdue card is important, whatever its priority', () {
      expect(
        boardLabel([_card(due: yesterday)], _now),
        BoardLabel.important,
      );
    });

    test('high priority due today or tomorrow is important', () {
      expect(
        boardLabel([_card(priority: 3, due: tomorrow)], _now),
        BoardLabel.important,
      );
    });

    test('other priorities due soon are deadlines', () {
      expect(
        boardLabel([_card(priority: 2, due: today)], _now),
        BoardLabel.deadlines,
      );
      expect(
        boardLabel([_card(due: tomorrow)], _now),
        BoardLabel.deadlines,
      );
    });

    test('five cards in progress are many tasks', () {
      final cards = List.generate(
        5,
        (_) => _card(status: CardStatus.inProgress, due: later),
      );
      expect(boardLabel(cards, _now), BoardLabel.manyTasks);
      expect(boardLabel(cards.take(4), _now), BoardLabel.noProblems);
    });

    test('rules apply top to bottom: important beats the rest', () {
      final cards = [
        ...List.generate(6, (_) => _card(status: CardStatus.inProgress)),
        _card(priority: 1, due: today),
        _card(due: yesterday),
      ];
      expect(boardLabel(cards, _now), BoardLabel.important);
    });

    test('done cards are ignored', () {
      expect(
        boardLabel([_card(status: CardStatus.done, due: yesterday)], _now),
        BoardLabel.noProblems,
      );
    });

    test('deadline colour: overdue red, soon orange, later neutral', () {
      expect(deadlineUrgency(yesterday, _now), Urgency.stage1);
      expect(deadlineUrgency(tomorrow, _now), Urgency.stage2);
      expect(deadlineUrgency(later, _now), isNull);
    });
  });

  group('KanbanRepository.moveCard', () {
    late Isar isar;
    late KanbanRepository repo;
    late List<String> uids;

    Future<List<String>> titles(CardStatus status) async =>
        (await isar.kanbanCards
                .filter()
                .statusEqualTo(status)
                .sortByPosition()
                .findAll())
            .map((c) => c.title)
            .toList();

    setUp(() async {
      isar = await openTestIsar();
      repo = KanbanRepository(isar);
      uids = [];
      for (final t in ['a', 'b', 'c']) {
        final uid = await repo.addCard('b');
        await repo.updateCard(uid, title: t);
        uids.add(uid);
      }
    });

    test('reorders inside a column', () async {
      await repo.moveCard(uids[2], CardStatus.notStarted, 0);
      expect(await titles(CardStatus.notStarted), ['c', 'a', 'b']);
    });

    test('moving to done completes the card, moving back reopens it', () async {
      await repo.moveCard(uids[1], CardStatus.done, 0);
      expect(await titles(CardStatus.notStarted), ['a', 'c']);
      expect(await titles(CardStatus.done), ['b']);
      var card =
          await isar.kanbanCards.filter().uidEqualTo(uids[1]).findFirst();
      expect(card!.isCompleted, isTrue);

      await repo.moveCard(uids[1], CardStatus.inProgress, 0);
      card = await isar.kanbanCards.filter().uidEqualTo(uids[1]).findFirst();
      expect(card!.isCompleted, isFalse);
      expect(await titles(CardStatus.inProgress), ['b']);
    });
  });
}
