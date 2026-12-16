import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/shared/widgets/action_panel.dart';

Widget _switcher(bool open) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: PanelSwitcher(
            open: open,
            row: const SizedBox(height: 100, width: 300),
            panel: const SizedBox(height: 54, width: 300),
          ),
        ),
      ),
    );

void main() {
  testWidgets('a taller row shrinks smoothly into the panel and back',
      (tester) async {
    await tester.pumpWidget(_switcher(false));
    double height() => tester.getSize(find.byType(PanelSwitcher)).height;
    expect(height(), 100);

    await tester.pumpWidget(_switcher(true));
    await tester.pump(const Duration(milliseconds: 120));
    expect(height(), allOf(greaterThan(54), lessThan(100)),
        reason: 'mid-animation, not a jump');
    await tester.pumpAndSettle();
    expect(height(), 54);

    await tester.pumpWidget(_switcher(false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(height(), allOf(greaterThan(54), lessThan(100)));
    await tester.pumpAndSettle();
    expect(height(), 100);
  });
}
