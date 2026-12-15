import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/nine/nine_screen.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';

import 'helpers.dart';

Widget _app(Isar isar) => ProviderScope(
      overrides: testOverrides(isar, DateTime(2026, 12, 15, 9)),
      child: testApp(const NineScreen()),
    );

Future<void> _seed(Isar isar) async {
  final nine = NineRepository(isar);
  await nine.add(
    title: 'Помыть пол в квартире',
    size: NineSize.big,
    durationSeconds: 2 * 3600,
  );
  await nine.add(
    title: 'Написать новую функцию',
    size: NineSize.medium,
    durationSeconds: 30 * 60,
  );
  await nine.add(
    title: 'Сказать Claude спасибо',
    size: NineSize.small,
    durationSeconds: 2,
  );
  final done = await isar.nineThings
      .filter()
      .titleEqualTo('Написать новую функцию')
      .findFirst();
  await nine.setDone(done!.uid, true);
}

void main() {
  setUpAll(loadAppFonts);

  for (final (width, height) in [(360.0, 780.0), (412.0, 915.0)]) {
    testWidgets('empty at ${width}x$height', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      setViewport(tester, width, height: height);
      await tester.pumpWidget(_app(isar));
      await settleIsar(tester);

      expect(find.text('Дела не заполнены'), findsOneWidget);
      expect(find.text('Можно добавить до девяти дел'), findsOneWidget);
      expect(find.byTooltip('Добавить дело'), findsNWidgets(9));
      final finish = tester.widget<WideButton>(find.byType(WideButton));
      expect(finish.onPressed, isNull, reason: 'nothing done yet');
      expect(tester.takeException(), isNull);
    });

    testWidgets('filled at ${width}x$height', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() => _seed(isar));
      setViewport(tester, width, height: height);
      await tester.pumpWidget(_app(isar));
      await settleIsar(tester);

      // Remaining counts only unfinished: 2 h + 2 s.
      expect(find.text('Осталось: 2 ч'), findsOneWidget);
      expect(find.text('1 из 9 завершено'), findsOneWidget);
      expect(find.byTooltip('Добавить дело'), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('finish day removes done items after confirmation',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    await tester.runAsync(() => _seed(isar));
    setViewport(tester, 412, height: 915);
    await tester.pumpWidget(_app(isar));
    await settleIsar(tester);

    await tester.tap(find.text('Завершить день'));
    await tester.pumpAndSettle();
    expect(find.text('Завершить?'), findsOneWidget);
    await tester.tap(find.text('Завершить'));
    await tester.pumpAndSettle();
    await settleIsar(tester);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(NineScreen)));
    final titles =
        container.read(nineThingsProvider).requireValue.map((t) => t.title);
    expect(titles, isNot(contains('Написать новую функцию')));
    expect(titles, hasLength(2));
  });

  testWidgets('«+» in a section opens the dialog with its size',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    setViewport(tester, 412, height: 915);
    await tester.pumpWidget(_app(isar));
    await settleIsar(tester);

    // The 5th «+» belongs to «Пять маленьких» (1 big + 3 medium before it).
    await tester.tap(find.byTooltip('Добавить дело').at(4));
    await tester.pumpAndSettle();
    expect(find.text('Маленькое'), findsOneWidget);
    expect(find.text('Добавить'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
