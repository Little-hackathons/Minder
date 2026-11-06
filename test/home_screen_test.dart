import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/features/home/home_screen.dart';
import 'package:minder/shared/models/app_models.dart';

import 'helpers.dart';

final _now = DateTime(2026, 11, 6, 8, 15);

Future<void> _pumpHome(
  WidgetTester tester,
  Isar isar,
  double width, {
  double height = 780,
}) async {
  setViewport(tester, width, height: height);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(isar, _now),
      child: testApp(const HomeScreen()),
    ),
  );
  // Isar delivers query results asynchronously, outside the fake clock.
  await settleIsar(tester);
}

Future<void> _seed(Isar isar) async {
  final t = DateTime(2026, 11, 1);
  await isar.writeTxn(() async {
    await isar.checklists.putAll([
      Checklist()
        ..uid = 'morning'
        ..title = 'Утренний'
        ..colorValue = 0
        ..isTemplate = false
        ..isPinned = false
        ..windowStart = 7 * 60
        ..windowEnd = 11 * 60
        ..createdAt = t
        ..updatedAt = t
        ..syncVersion = 1,
      Checklist()
        ..uid = 'shopping'
        ..title = 'Список покупок'
        ..colorValue = 0
        ..isTemplate = false
        ..isPinned = false
        ..position = 1
        ..createdAt = t
        ..updatedAt = t
        ..syncVersion = 1,
    ]);
    await isar.nineThings.putAll([
      NineThing()
        ..uid = 'n1'
        ..title = 'Помыть пол'
        ..size = NineSize.big
        ..durationSeconds = 7200
        ..createdAt = t
        ..updatedAt = t,
      NineThing()
        ..uid = 'n2'
        ..title = 'Новая функция'
        ..size = NineSize.medium
        ..durationSeconds = 1800
        ..isCompleted = true
        ..createdAt = t
        ..updatedAt = t,
    ]);
    var n = 0;
    EisenhowerTask task(int q, {bool done = false}) => EisenhowerTask()
      ..uid = 'task-${n++}'
      ..title = 'task'
      ..description = ''
      ..quadrant = q
      ..isCompleted = done
      ..position = 0
      ..createdAt = t
      ..updatedAt = t
      ..syncVersion = 1;
    await isar.eisenhowerTasks.putAll([
      for (var i = 0; i < 7; i++) task(1),
      task(1, done: true),
      for (var i = 0; i < 3; i++) task(2),
    ]);
    await isar.kanbanBoards.put(
      KanbanBoard()
        ..uid = 'b'
        ..title = 'Книги'
        ..colorValue = 0
        ..position = 0
        ..createdAt = t
        ..updatedAt = t
        ..syncVersion = 1,
    );
    KanbanCard card(String title, DateTime due, int priority) => KanbanCard()
      ..uid = title
      ..title = title
      ..boardUid = 'b'
      ..columnUid = ''
      ..description = ''
      ..position = 0
      ..priority = priority
      ..colorValue = 0
      ..dueDate = due
      ..isCompleted = false
      ..createdAt = t
      ..updatedAt = t
      ..syncVersion = 1;
    await isar.kanbanCards.putAll([
      card('Прочитать «Что делать?»', DateTime(2026, 11, 6), 3),
      card('Посмотреть видео с актёрскими упражнениями', DateTime(2026, 11, 7),
          1),
      card('Далеко', DateTime(2026, 11, 20), 3),
    ]);
  });
}

void main() {
  setUpAll(loadAppFonts);

  // 360×780 is the S22; 360×640 a short phone; 412×915 a tall one.
  for (final (width, height) in [
    (360.0, 780.0),
    (360.0, 640.0),
    (412.0, 915.0)
  ]) {
    testWidgets('empty home at ${width}x$height', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await _pumpHome(tester, isar, width, height: height);

      expect(find.text('Дела не заполнены'), findsOneWidget);
      expect(find.text('Создать первый список'), findsOneWidget);
      expect(find.text('Добавить первую доску'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(4));
      expect(find.byType(Scrollable), findsNothing,
          reason: 'home must not scroll');
      expect(tester.takeException(), isNull);
    });

    testWidgets('filled home at ${width}x$height', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() => _seed(isar));
      await _pumpHome(tester, isar, width, height: height);

      expect(find.text('1/9 завершено'), findsOneWidget);
      // 8:15 is inside the 7:00-11:00 window of «Утренний».
      expect(find.text('Утренний'), findsOneWidget);
      expect(find.text('7:00-11:00'), findsOneWidget);
      // Active (not done) tasks per quadrant.
      expect(find.text('7'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      // Cards due today/tomorrow only.
      expect(find.text('Прочитать «Что делать?»'), findsOneWidget);
      expect(find.text('Далеко'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('outside every window the list block says so', (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    await tester.runAsync(() => _seed(isar));
    setViewport(tester, 412);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 13)),
        child: testApp(const HomeScreen()),
      ),
    );
    await settleIsar(tester);
    expect(find.text('Сейчас без расписания'), findsOneWidget);
    expect(find.text('Время твоё'), findsOneWidget);
  });
}
