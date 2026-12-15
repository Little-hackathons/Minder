import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/data/kanban_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_board_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_card_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_screen.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/linked_text.dart';

import 'helpers.dart';

final _now = DateTime(2026, 11, 6, 15);

Future<void> _board(Isar isar, String uid, String title, int position) =>
    isar.writeTxn(
      () => isar.kanbanBoards.put(
        KanbanBoard()
          ..uid = uid
          ..title = title
          ..position = position
          ..createdAt = _now
          ..updatedAt = _now,
      ),
    );

Future<String> _card(
  Isar isar,
  String board,
  String title, {
  int priority = 0,
  DateTime? due,
  CardStatus status = CardStatus.notStarted,
}) async {
  final repo = KanbanRepository(isar);
  final uid = await repo.addCard(board);
  await repo.updateCard(
    uid,
    title: title,
    priority: priority,
    dueDate: due,
    description: 'https://books.yandex.ru/books/zpihHbFjnbgbhg?utm_campaign',
  );
  if (status != CardStatus.notStarted) await repo.moveCard(uid, status, 0);
  return uid;
}

Widget _app(Isar isar, Widget screen) => ProviderScope(
      overrides: testOverrides(isar, _now),
      child: testApp(screen),
    );

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 412.0]) {
    testWidgets('boards grid with labels at $width dp', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() async {
        await _board(isar, 'b1', 'Театральный клуб', 0);
        await _card(isar, 'b1', 'Просрочено', due: DateTime(2026, 11, 1));
        await _board(isar, 'b2', 'IThub веб-разработчик', 1);
        await _card(isar, 'b2', 'Скоро', due: DateTime(2026, 11, 7));
        await _board(isar, 'b3', 'Посвят', 2);
      });
      setViewport(tester, width, height: 780);
      await tester.pumpWidget(_app(isar, const KanbanScreen()));
      await settleIsar(tester);

      expect(find.text('Важное!'), findsOneWidget);
      expect(find.text('Дедлайны!'), findsOneWidget);
      expect(find.text('Нет проблем'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('board: three columns, counters, «+» only under the first',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    await tester.runAsync(() async {
      await _board(isar, 'b', 'Театральный клуб', 0);
      await _card(isar, 'b', 'Большая книга тренингов',
          priority: 3, due: DateTime(2026, 11, 3));
      await _card(isar, 'b', 'Видео с упражнениями', priority: 1);
      await _card(isar, 'b', 'ТГ сообщество', status: CardStatus.done);
    });
    setViewport(tester, 360, height: 780);
    await tester.pumpWidget(
      _app(isar, const KanbanBoardScreen(boardUid: 'b')),
    );
    await settleIsar(tester);

    expect(find.text('Не начаты'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.byTooltip('Добавить карточку'), findsOneWidget);
    expect(find.text('Высокий'), findsOneWidget);
    expect(find.text('3 нояб.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long press and drag moves a card to the next column',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    late String uid;
    await tester.runAsync(() async {
      await _board(isar, 'b', 'Доска', 0);
      uid = await _card(isar, 'b', 'Перетащи меня');
    });
    setViewport(tester, 412, height: 780);
    await tester.pumpWidget(
      _app(isar, const KanbanBoardScreen(boardUid: 'b')),
    );
    await settleIsar(tester);

    final start = tester.getCenter(find.text('Перетащи меня'));
    final gesture = await tester.startGesture(start);
    // A short touch does nothing: the card needs a long press.
    await tester.pump(const Duration(milliseconds: 400));
    // The next column peeks in at x ≥ 351 (design px).
    for (var i = 0; i < 20; i++) {
      await gesture.moveTo(
        Offset.lerp(start, const Offset(370, 220), (i + 1) / 20)!,
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await settleIsar(tester);

    final card = (await tester.runAsync(
      () => isar.kanbanCards.filter().uidEqualTo(uid).findFirst(),
    ))!;
    expect(card.status, CardStatus.inProgress);
    expect(tester.takeException(), isNull);
  });

  testWidgets('card screen saves priority and title', (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    late String uid;
    await tester.runAsync(() async {
      await _board(isar, 'b', 'Доска', 0);
      uid = await _card(isar, 'b', 'Старое название');
    });
    setViewport(tester, 360, height: 780);
    await tester.pumpWidget(_app(isar, KanbanCardScreen(cardUid: uid)));
    await settleIsar(tester);

    expect(find.text('Приоритет'), findsOneWidget);
    expect(find.text('Без дедлайна'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Средний'));
    await tester.enterText(find.byType(TextField).first, 'Новое название');
    await tester.pump(const Duration(milliseconds: 600));
    await settleIsar(tester);

    // Read through the screen's own provider: a direct database read here
    // would wait on writes started inside the test's fake clock.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(KanbanCardScreen)),
    );
    final card = container
        .read(allCardsProvider)
        .requireValue
        .firstWhere((c) => c.uid == uid);
    expect(card.priority, 2);
    expect(card.title, 'Новое название');

    // Leave the screen and let its save-on-leave finish before tear-down.
    await tester.pumpWidget(const SizedBox());
    await settleIsar(tester);
  });

  testWidgets('description: links underlined, a tap elsewhere edits',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    late String uid;
    await tester.runAsync(() async {
      await _board(isar, 'b', 'Доска', 0);
      uid = await _card(isar, 'b', 'Книга');
    });
    setViewport(tester, 360, height: 780);
    await tester.pumpWidget(_app(isar, KanbanCardScreen(cardUid: uid)));
    await settleIsar(tester);

    // Read mode: one text field (the title), the description is text.
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(LinkedText), findsOneWidget);

    await tester.tapAt(
      tester.getBottomRight(find.byType(LinkedText)) - const Offset(4, 4),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox());
    await settleIsar(tester);
  });
}
