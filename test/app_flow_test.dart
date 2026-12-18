import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/app/router.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/features/eisenhower/presentation/screens/quadrant_screen.dart';
import 'package:minder/l10n/l10n.dart';

import 'package:minder/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_screen.dart';
import 'helpers.dart';

/// Flows through the real router: a tab navigator inside the root one, as
/// on the phone. Sheets and dialogs live on the root navigator, so this is
/// where «closes the screen instead of the sheet» bugs show up.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('Phone navigation, quick capture with keyboard and folder menu',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    setViewport(tester, 360, height: 640);
    await tester.pumpWidget(ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
        child: MaterialApp.router(
            theme: AppTheme.dark(),
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router)));
    router.go('/home');
    await settleIsar(tester);
    await tester.pumpAndSettle();
    for (final label in ['Списки', 'Канбан', 'Списки', 'Главная']) {
      await tester.tap(find.bySemanticsLabel(label).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 45));
      expect(find.byType(ChecklistsScreen),
          label == 'Списки' ? findsOneWidget : findsNothing);
      expect(find.byType(KanbanScreen),
          label == 'Канбан' ? findsOneWidget : findsNothing);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Создать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Быстрая запись'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Позвонить в пятницу');
    expect(find.text('Сохранить').hitTestable(), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    tester.view.resetViewInsets();
    await settleIsar(tester);
    await tester.pumpAndSettle();
    expect(find.text('Позвонить в пятницу'), findsOneWidget);
    await tester.tap(find.byTooltip('Входящие'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.folder_open_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Корзина'));
    await tester.pumpAndSettle();
    expect(find.text('Корзина'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Входящие'), findsOneWidget);
  });

  testWidgets('Quick capture, review and restore on desktop', (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    setViewport(tester, 1280, height: 800);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );

    router.go('/home');
    await settleIsar(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Тестовая запись');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleIsar(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('/inbox')));
    await settleIsar(tester);
    await tester.pumpAndSettle();
    expect(find.text('Тестовая запись'), findsOneWidget);
    await tester.tap(find.text('Разобрать входящие'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await settleIsar(tester);
    await tester.pumpAndSettle();
    expect(find.text('Тестовая запись'), findsNothing);
    router.go('/trash');
    await settleIsar(tester);
    await tester.pumpAndSettle();
    expect(find.text('Тестовая запись'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Во входящие'));
    await settleIsar(tester);
    router.go('/inbox');
    await settleIsar(tester);
    await tester.pumpAndSettle();
    expect(find.text('Тестовая запись'), findsOneWidget);
    router.go('/home');
    await tester.pumpAndSettle();
  });

  testWidgets('Desktop dashboard and navigation adapt to window size',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    setViewport(tester, 1280, height: 800);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );

    router.go('/home');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('/checklists')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    final fading = find.byWidgetPredicate((widget) =>
        widget is FadeTransition &&
        widget.opacity.value > 0 &&
        widget.opacity.value < 1);
    expect(
        find.ancestor(
            of: find.byKey(const ValueKey('/checklists')), matching: fading),
        findsNothing);
    expect(find.descendant(of: fading, matching: find.text('Списки')),
        findsOneWidget);
    await tester.pumpAndSettle();
    expect(fading, findsNothing);
    // Interrupt each reveal before the previous route has settled.
    for (final path in ['/kanban', '/checklists', '/kanban']) {
      await tester.tap(find.byKey(ValueKey(path)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 45));
      expect(find.byType(ChecklistsScreen),
          path == '/checklists' ? findsOneWidget : findsNothing);
      expect(find.byType(KanbanScreen),
          path == '/kanban' ? findsOneWidget : findsNothing);
    }
    await tester.pumpAndSettle();
    for (final width in [1280.0, 860.0, 1600.0]) {
      setViewport(tester, width, height: 800);
      for (final path in [
        '/home',
        '/checklists',
        '/kanban',
        '/eisenhower',
        '/home/nine'
      ]) {
        router.go(path);
        await settleIsar(tester);
        await tester.pumpAndSettle();
        expect(find.byType(FilledButton), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    }
    router.go('/home');
    await tester.pumpAndSettle();
  });

  testWidgets('«Переместить → Девять дел» opens the transfer dialog',
      (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    await tester.runAsync(
      () => MatrixRepository(isar)
          .add(Quadrant.importantUrgent, 'Записать Лене озвучку'),
    );
    setViewport(tester, 360, height: 780);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 11, 6, 9)),
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    router.go('/eisenhower');
    await settleIsar(tester);
    router.push('/eisenhower/q/1');
    await settleIsar(tester);
    await tester.pumpAndSettle();
    expect(find.byType(QuadrantScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Ещё').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Переместить'));
    await tester.pumpAndSettle();
    expect(find.text('Переместить в'), findsOneWidget);

    await tester.tap(find.text('Девять дел'));
    await tester.pumpAndSettle();

    // The sheet closed, the quadrant is still there and the dialog is open
    // with the task's title.
    expect(find.text('Переместить в'), findsNothing);
    expect(find.byType(QuadrantScreen), findsOneWidget);
    expect(find.text('Записать Лене озвучку'), findsWidgets);
    expect(find.text('Выбрать'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
