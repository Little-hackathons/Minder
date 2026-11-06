import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/features/settings/design_gallery_screen.dart';
import 'package:minder/shared/widgets/bottom_nav.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';

Widget _app(Widget home) => MaterialApp(theme: AppTheme.dark(), home: home);

Future<void> _setWidth(WidgetTester tester, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 800);
  addTearDown(tester.view.reset);
}

/// Loads the real Nexa fonts: the default test font draws every glyph as a
/// full-width box, which would make every overflow check meaningless.
Future<void> _loadFonts() async {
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
}

void main() {
  setUpAll(_loadFonts);

  test('theme carries the design typography', () {
    final theme = AppTheme.dark();
    final typography = theme.extension<AppTypography>()!;
    expect(typography.body.fontFamily, 'NexaText');
    expect(typography.body.fontSize, 20);
    expect(typography.body.height, 26 / 20);
    expect(typography.labelAccent.fontFamily, 'Nexa');
    expect(typography.labelAccent.fontWeight, FontWeight.w900);
    expect(typography.display.fontWeight, FontWeight.w800);
    expect(theme.brightness, Brightness.dark);
  });

  for (final width in [360.0, 412.0]) {
    testWidgets('gallery lays out without overflow at $width dp',
        (tester) async {
      await _setWidth(tester, width);
      await tester.pumpWidget(_app(const DesignGalleryScreen()));
      await tester.pumpAndSettle();

      // Scroll through the whole page so every section gets laid out.
      final list = find.byType(Scrollable).first;
      for (var i = 0; i < 30; i++) {
        await tester.drag(list, const Offset(0, -400));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom nav fits at $width dp', (tester) async {
      await _setWidth(tester, width);
      NavTab? selected;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: MinderBottomNav(
                  current: NavTab.home,
                  onSelect: (tab) => selected = tab,
                  onFab: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.bySemanticsLabel('Матрица'));
      expect(selected, NavTab.matrix);
    });
  }

  testWidgets('text input dialog returns the trimmed value', (tester) async {
    String? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showTextInputDialog(
              context,
              title: 'Новый список',
              hint: 'Название списка...',
              confirmLabel: 'Создать',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Confirm is disabled while the field is empty.
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(find.text('Новый список'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Утренний  ');
    await tester.pump();
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(result, 'Утренний');
  });
}
