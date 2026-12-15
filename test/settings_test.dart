import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/settings/settings_screen.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('choosing English stores the language', (tester) async {
    final isar = (await tester.runAsync(openTestIsar))!;
    setViewport(tester, 360, height: 780);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(isar, DateTime(2026, 12, 15)),
        child: testApp(const SettingsScreen()),
      ),
    );
    await settleIsar(tester);
    expect(find.text('Язык'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('English'));
    await settleIsar(tester);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    expect(container.read(settingsProvider).requireValue.languageCode, 'en');
  });
}
