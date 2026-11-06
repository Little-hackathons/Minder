import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/design_scale.dart';

/// Loads the real Nexa fonts: the default test font draws every glyph as a
/// full-width box, which would make every overflow check meaningless.
Future<void> loadAppFonts() async {
  Future<ByteData> bytes(String file) async =>
      ByteData.sublistView(await File('assets/fonts/$file').readAsBytes());

  await (FontLoader('Nexa')
        ..addFont(bytes('Nexa-Regular_0.otf'))
        ..addFont(bytes('Nexa-Bold_0.otf'))
        ..addFont(bytes('Nexa-Black_0.otf')))
      .load();
  await (FontLoader('NexaText')
        ..addFont(bytes('NexaText-Regular.otf'))
        ..addFont(bytes('NexaText-Bold_0.otf'))
        ..addFont(bytes('NexaText-Heavy.otf')))
      .load();
  await initializeDateFormatting();
}

/// A MaterialApp with the app theme and localisation (Russian by default).
Widget testApp(Widget home, {Locale locale = const Locale('ru')}) =>
    MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    );

/// Emulates a phone [width]×[height] dp wide, scaled like the app does
/// (MinderBinding): the test view's density is set to the design scale, so
/// layout happens at 423 logical px and touches convert the same way.
void setViewport(WidgetTester tester, double width, {double height = 900}) {
  tester.view.devicePixelRatio = DesignScale.scaleFor(width);
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

/// A fresh empty database in a temp folder, deleted after the test.
Future<Isar> openTestIsar() async {
  await Isar.initializeIsarCore(download: true);
  final dir = await Directory.systemTemp.createTemp('minder_test_');
  final isar = await DatabaseService.open(dir.path);
  addTearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });
  return isar;
}

/// Provider overrides for widget tests: the test database and a fixed clock.
List<Override> testOverrides(Isar isar, DateTime now) => [
      isarProvider.overrideWithValue(isar),
      clockProvider.overrideWith((ref) => Stream.value(now)),
    ];

/// Lets Isar deliver its query results (they arrive on real async time,
/// outside the test's fake clock) and rebuilds until the tree is stable.
Future<void> settleIsar(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 30));
  }
}
