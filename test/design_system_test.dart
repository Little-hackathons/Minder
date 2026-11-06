import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/features/settings/design_gallery_screen.dart';
import 'package:minder/shared/widgets/bottom_nav.dart';
import 'package:minder/shared/widgets/minder_block.dart';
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
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenEdge,
                ),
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

  // Figma 37:1214 / 37:1210 / 118:203: the tab and the badge hug their text
  // (203 and 178 px wide in a 405 px block), the dialog title stays on one
  // line (tab 53 px high).
  testWidgets('tab, badge and dialog title hug their text', (tester) async {
    await _setWidth(tester, 412);
    await tester.pumpWidget(
      _app(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTab(title: 'Девять дел', chevron: true),
                CornerBadge(label: '1/9 завершено'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tab = tester.getSize(find.byType(SectionTab));
    expect(tab.height, 36);
    expect(tab.width, inInclusiveRange(185, 225));
    final badge = tester.getSize(find.byType(CornerBadge));
    expect(badge.height, 36);
    expect(badge.width, inInclusiveRange(160, 200));

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showTextInputDialog(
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
    final title = tester.getSize(find.text('Новый список'));
    expect(title.height, 30, reason: 'title must fit on one line');
    expect(tester.takeException(), isNull);
  });
}
