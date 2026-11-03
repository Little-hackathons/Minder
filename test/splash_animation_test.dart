import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:vasion/shared/widgets/splash_animation.dart';

void main() {
  late LottieComposition composition;

  setUpAll(() async {
    final bytes = await File('assets/animations/splash.json').readAsBytes();
    composition = await LottieComposition.fromBytes(bytes);
  });

  Future<void> pumpSplash(WidgetTester tester, VoidCallback onFinished) {
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SplashAnimation(
          composition: composition,
          onFinished: onFinished,
        ),
      ),
    );
  }

  double progress(WidgetTester tester) =>
      tester.widget<Lottie>(find.byType(Lottie)).controller!.value;

  test('splash animation parses without unsupported features', () {
    expect(composition.duration, const Duration(seconds: 2));
    expect(composition.warnings, isEmpty);
  });

  testWidgets('splash plays once and holds the last frame', (tester) async {
    var finished = 0;
    await pumpSplash(tester, () => finished++);

    // ~1.9s of 120 Hz frames.
    for (var i = 0; i < 228; i++) {
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(finished, 0);

    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(finished, 1);
    expect(progress(tester), 1.0);

    await tester.pump(const Duration(seconds: 5));
    expect(finished, 1);
    expect(progress(tester), 1.0);
  });

  testWidgets('a stalled frame does not skip the animation', (tester) async {
    var finished = 0;
    await pumpSplash(tester, () => finished++);
    await tester.pump(const Duration(milliseconds: 16));
    final before = progress(tester);

    // Cold-start hitch: one frame arrives 1.5s late.
    await tester.pump(const Duration(milliseconds: 1500));

    final step = progress(tester) - before;
    final maxStep = SplashAnimation.maxFrameStep.inMicroseconds /
        composition.duration.inMicroseconds;
    expect(step, closeTo(maxStep, 1e-9));
    expect(finished, 0);
  });
}
