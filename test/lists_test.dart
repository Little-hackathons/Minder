import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/data/lists_repository.dart';
import 'package:minder/features/checklists/presentation/screens/checklist_detail_screen.dart';
import 'package:minder/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/task_row.dart';

import 'helpers.dart';

Future<void> _addList(
  Isar isar,
  String uid,
  String title, {
  TimeWindow? window,
  int position = 0,
}) async {
  final t = DateTime(2026, 11, 1);
  await isar.writeTxn(
    () => isar.checklists.put(
      Checklist()
        ..uid = uid
        ..title = title
        ..colorValue = 0
        ..isTemplate = false
        ..isPinned = false
        ..windowStart = window?.start
        ..windowEnd = window?.end
        ..position = position
        ..createdAt = t
        ..updatedAt = t
        ..syncVersion = 1,
    ),
  );
}

Future<List<ChecklistItem>> _items(Isar isar, String list) =>
    isar.checklistItems
        .filter()
        .checklistUidEqualTo(list)
        .sortByPosition()
        .findAll();

void main() {
  setUpAll(loadAppFonts);

  group('ListsRepository', () {
    late Isar isar;
    late ListsRepository repo;

    setUp(() async {
      isar = await openTestIsar();
      repo = ListsRepository(isar);
      await _addList(isar, 'l', 'Утренний');
      for (final t in ['a', 'b', 'c', 'd']) {
        await repo.addItem('l', t, durationSeconds: 60);
      }
    });

    test('reorder moves open items and keeps done ones in place', () async {
      var items = await _items(isar, 'l');
      await repo.setDone(items[1].uid, true); // b done
      items = await _items(isar, 'l');
      final byTitle = {for (final i in items) i.title: i.uid};

      await repo
          .reorderOpenItems('l', [byTitle['d']!, byTitle['a']!, byTitle['c']!]);
      items = await _items(isar, 'l');
      expect(items.map((i) => i.title), ['d', 'b', 'a', 'c']);

      // «Сбросить список»: b comes back unchecked where it was.
      await repo.reset('l');
      items = await _items(isar, 'l');
      expect(items.map((i) => i.title), ['d', 'b', 'a', 'c']);
      expect(items.every((i) => !i.isCompleted), isTrue);
    });

    test('clearDone deletes only done items', () async {
      final items = await _items(isar, 'l');
      await repo.setDone(items[0].uid, true);
      await repo.setDone(items[2].uid, true);
      expect(await repo.clearDone('l'), 2);
      expect((await _items(isar, 'l')).map((i) => i.title), ['b', 'd']);
    });

    test('a window that overlaps another list is refused', () async {
      await _addList(
        isar,
        'm',
        'Вечерний',
        window: const TimeWindow(19 * 60, 1440),
      );
      final conflict =
          await repo.setWindow('l', const TimeWindow(23 * 60, 2 * 60));
      expect(conflict?.uid, 'm');
      final list = await isar.checklists.filter().uidEqualTo('l').findFirst();
      expect(list!.hasWindow, isFalse);

      // Touching is fine.
      expect(
        await repo.setWindow('l', const TimeWindow(7 * 60, 19 * 60)),
        isNull,
      );
    });

    test('deleting a list deletes its items', () async {
      await repo.delete('l');
      expect(await _items(isar, 'l'), isEmpty);
    });
  });

  for (final width in [360.0, 412.0]) {
    testWidgets('lists screen at $width dp', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() async {
        await _addList(
          isar,
          'l1',
          'Утренний',
          window: const TimeWindow(7 * 60, 11 * 60),
        );
        await _addList(
          isar,
          'l2',
          'Еженедельная рефлексия и планирование на неделю',
          position: 1,
        );
      });
      setViewport(tester, width, height: 780);
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
          child: testApp(const ChecklistsScreen()),
        ),
      );
      await settleIsar(tester);

      expect(find.text('7:00-11:00'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // «⋮» turns the row into the action panel.
      await tester.tap(find.byTooltip('Ещё').first);
      await tester.pump();
      expect(find.text('Время'), findsOneWidget);
      expect(find.text('Изменить'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('list detail at $width dp', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() async {
        await _addList(isar, 'l', 'Утренний');
        final repo = ListsRepository(isar);
        await repo.addItem('l', 'Зарядка для тела', durationSeconds: 300);
        await repo.addItem('l', 'Принять таблы', durationSeconds: 30);
        await repo.addItem('l', 'Выпить воды', durationSeconds: 10);
        final items = await _items(isar, 'l');
        await repo.setDone(items[2].uid, true);
      });
      setViewport(tester, width, height: 780);
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
          child: testApp(const ChecklistDetailScreen(uid: 'l')),
        ),
      );
      await settleIsar(tester);

      // Remaining = unfinished only: 5 min + 30 s.
      expect(find.text('Осталось: 5 мин 30 сек'), findsOneWidget);
      expect(find.text('1 из 3 выполнено'), findsOneWidget);
      expect(find.text('33%'), findsOneWidget);
      expect(find.text('Сбросить список'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Adding an item through the field.
      await tester.enterText(find.byType(TextField), 'Почистить зубы');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleIsar(tester);
      expect(find.text('1 из 4 выполнено'), findsOneWidget);
    });
  }

  testWidgets('dragging the handle reorders open items', (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    await tester.runAsync(() async {
      await _addList(isar, 'l', 'Утренний');
      final repo = ListsRepository(isar);
      for (final t in ['Первый', 'Второй', 'Третий']) {
        await repo.addItem('l', t);
      }
    });
    setViewport(tester, 412, height: 780);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
        child: testApp(const ChecklistDetailScreen(uid: 'l')),
      ),
    );
    await settleIsar(tester);

    final handle = find.byType(DragHandleBars).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 7));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await settleIsar(tester);

    final titles = (await tester.runAsync(() => _items(isar, 'l')))!
        .map((i) => i.title)
        .toList();
    expect(titles, ['Второй', 'Первый', 'Третий']);
    expect(tester.takeException(), isNull);
  });
}
