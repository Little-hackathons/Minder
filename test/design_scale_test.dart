import 'package:flutter/gestures.dart';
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

  test('touches are converted into scaled units', () {
    const scale = 360 / 423;
    final event = scalePointerEvent(
      const PointerMoveEvent(
        position: Offset(180, 390),
        delta: Offset(36, 0),
      ),
      scale,
    );
    expect(event.position.dx, closeTo(180 / scale, 1e-9));
    expect(event.position.dy, closeTo(390 / scale, 1e-9));
    expect(event.delta.dx, closeTo(36 / scale, 1e-9));
  });

  testWidgets('a 360 dp phone lays out at the design width', (tester) async {
    setViewport(tester, 360, height: 780);
    late Size logical;
    late Offset boxTopLeft;
    final key = GlobalKey();
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            logical = MediaQuery.sizeOf(context);
            return Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(key: key, width: 100, height: 100),
            );
          },
        ),
      ),
    );
    expect(logical.width, closeTo(423, 1e-6));
    expect(logical.height, closeTo(780 * 423 / 360, 1e-6));

    // No transform anywhere: global and local coordinates agree, which is
    // what overlays (drag proxies, menus) rely on.
    boxTopLeft = tester.getTopLeft(find.byKey(key));
    expect(boxTopLeft.dx, closeTo(423 - 100, 1e-6));
    final box = key.currentContext!.findRenderObject()! as RenderBox;
    expect(box.localToGlobal(Offset.zero), boxTopLeft);
  });
}
