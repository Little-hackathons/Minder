import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:minder/features/eisenhower/presentation/screens/eisenhower_screen.dart';
import 'package:minder/features/eisenhower/presentation/screens/quadrant_screen.dart';
import 'package:minder/shared/models/app_models.dart';

import 'helpers.dart';

Future<EisenhowerTask> _task(Isar isar, String title) async =>
    (await isar.eisenhowerTasks.filter().titleEqualTo(title).findFirst())!;

void main() {
  setUpAll(loadAppFonts);

  group('matrix and nine things', () {
    late Isar isar;
    late MatrixRepository matrix;
    late NineRepository nine;

    setUp(() async {
      isar = await openTestIsar();
      matrix = MatrixRepository(isar);
      nine = NineRepository(isar);
      await matrix.add(Quadrant.importantUrgent, 'Записать озвучку');
      await matrix.add(Quadrant.importantUrgent, 'Врач ЛФК');
    });

    Future<NineThing> send(String title) async {
      final task = await _task(isar, title);
      await nine.add(
        title: task.title,
        size: NineSize.medium,
        durationSeconds: 1200,
        taskUid: task.uid,
      );
      return (await isar.nineThings
          .filter()
          .eisenhowerTaskUidEqualTo(task.uid)
          .findFirst())!;
    }

    test('done in nine things means done in the matrix', () async {
      final thing = await send('Записать озвучку');
      await nine.setDone(thing.uid, true);
      expect((await _task(isar, 'Записать озвучку')).isCompleted, isTrue);
      await nine.setDone(thing.uid, false);
      expect((await _task(isar, 'Записать озвучку')).isCompleted, isFalse);
    });

    test('a task in work cannot be checked off in the matrix', () async {
      await send('Записать озвучку');
      final task = await _task(isar, 'Записать озвучку');
      await matrix.setDone(task.uid, true);
      expect((await _task(isar, 'Записать озвучку')).isCompleted, isFalse);
    });

    test('deleting the item puts the task back, active', () async {
      final thing = await send('Записать озвучку');
      await nine.setDone(thing.uid, true);
      await nine.delete(thing.uid);
      final task = await _task(isar, 'Записать озвучку');
      expect(task.isCompleted, isFalse);
      expect(await isar.nineThings.count(), 0);
    });

    test('finish day removes done items with their tasks', () async {
      final done = await send('Записать озвучку');
      await send('Врач ЛФК');
      await nine.add(
        title: 'Своё дело',
        size: NineSize.small,
        durationSeconds: 60,
      );
      await nine.setDone(done.uid, true);

      expect(await nine.finishDay(), 1);
      expect(await isar.nineThings.count(), 2);
      expect(
        await isar.eisenhowerTasks
            .filter()
            .titleEqualTo('Записать озвучку')
            .count(),
        0,
      );
      expect(
        await isar.eisenhowerTasks.filter().titleEqualTo('Врач ЛФК').count(),
        1,
      );
    });

    test('deleting a task in work deletes its item too', () async {
      await send('Записать озвучку');
      await matrix.delete((await _task(isar, 'Записать озвучку')).uid);
      expect(await isar.nineThings.count(), 0);
    });

    test('a size accepts only its number of slots', () async {
      await nine.add(title: 'a', size: NineSize.big, durationSeconds: 60);
      await expectLater(
        nine.add(title: 'b', size: NineSize.big, durationSeconds: 60),
        throwsA(isA<NoFreeSlotException>()),
      );
      final things = await isar.nineThings.where().findAll();
      expect(freeSlots(things, NineSize.big), 0);
      expect(freeSlots(things, NineSize.small), 5);
    });

    test('done tasks go to the bottom of their quadrant', () async {
      final first = await _task(isar, 'Записать озвучку');
      await matrix.setDone(first.uid, true);
      final list = quadrantTasks(
        await isar.eisenhowerTasks.where().findAll(),
        Quadrant.importantUrgent,
      );
      expect(list.map((t) => t.title), ['Врач ЛФК', 'Записать озвучку']);
    });

    test('moving changes the quadrant', () async {
      final task = await _task(isar, 'Врач ЛФК');
      await matrix.move(task.uid, Quadrant.notImportantNotUrgent);
      expect((await _task(isar, 'Врач ЛФК')).quadrant, 4);
    });
  });

  const sizes = [(360.0, 780.0), (360.0, 640.0), (412.0, 915.0)];
  for (final (width, height) in sizes) {
    testWidgets('matrix screen at ${width}x$height', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() async {
        final m = MatrixRepository(isar);
        for (var i = 0; i < 7; i++) {
          await m.add(Quadrant.importantUrgent, 'task $i');
        }
        final t = await _task(isar, 'task 0');
        await NineRepository(isar).add(
          title: t.title,
          size: NineSize.small,
          durationSeconds: 60,
          taskUid: t.uid,
        );
      });
      setViewport(tester, width, height: height);
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
          child: testApp(const EisenhowerScreen()),
        ),
      );
      await settleIsar(tester);

      expect(find.text('1/7 в работе'), findsOneWidget);
      expect(find.textContaining('task '), findsNWidgets(3));
      expect(find.text('Не заполнено'), findsNothing);
      for (final heading in [
        'Важно и срочно',
        'Важно и несрочно',
        'Неважно и срочно',
        'Неважно и несрочно'
      ]) {
        await tester.scrollUntilVisible(find.text(heading), 120);
        await tester.pumpAndSettle();
        expect(find.text(heading).hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('quadrant screen shows the lightning for tasks in work',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    await tester.runAsync(() async {
      final m = MatrixRepository(isar);
      await m.add(Quadrant.importantUrgent, 'Записать Лене озвучку');
      await m.add(
        Quadrant.importantUrgent,
        'Решить проблему с готовкой завтраков утром, '
        'у меня не будет времени их готовить',
      );
      final t = await _task(isar, 'Записать Лене озвучку');
      await NineRepository(isar).add(
        title: t.title,
        size: NineSize.small,
        durationSeconds: 60,
        taskUid: t.uid,
      );
    });
    setViewport(tester, 360, height: 780);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
        child: testApp(
          const QuadrantScreen(quadrant: Quadrant.importantUrgent),
        ),
      ),
    );
    await settleIsar(tester);

    expect(find.text('Важно и срочно'), findsOneWidget);
    expect(find.text('Делай сейчас'), findsOneWidget);
    expect(find.byType(InWorkMark), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Ещё').first);
    await tester.pumpAndSettle();
    expect(find.text('Переместить'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
