import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/shared/widgets/design_scale.dart';

import 'helpers.dart';

void main() {
  test('scale follows the width, never above 1', () {
    expect(DesignScale.scaleFor(360), closeTo(360 / 423, 1e-9));
    expect(DesignScale.scaleFor(412), closeTo(412 / 423, 1e-9));
    expect(DesignScale.scaleFor(423), 1);
    expect(DesignScale.scaleFor(800), 1);
    expect(DesignScale.scaleFor(200), DesignScale.minScale);
  });

  testWidgets('a 360 dp phone lays out at the design width', (tester) async {
    setViewport(tester, 360, height: 780);
    late Size logical;
    var taps = 0;
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            logical = MediaQuery.sizeOf(context);
            return Align(
              alignment: Alignment.bottomRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 100, height: 100),
              ),
            );
          },
        ),
      ),
    );
    expect(logical.width, closeTo(423, 1e-6));
    expect(logical.height, closeTo(780 * 423 / 360, 1e-6));

    // The 100×100 box at the bottom-right covers 85×85 real pixels there.
    await tester.tapAt(const Offset(360 - 20, 780 - 20));
    expect(taps, 1);
    await tester.tapAt(const Offset(360 - 95, 780 - 20));
    expect(taps, 1, reason: 'outside the scaled box');
  });
}
