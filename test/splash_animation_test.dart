import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:minder/shared/widgets/splash_animation.dart';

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

    // The 2 s animation plays 1.5× faster: ~1.33 s. First ~1.25 s of
    // 120 Hz frames.
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(finished, 0);
    expect(progress(tester), lessThan(1.0));

    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(finished, 1);

    // The last frame is held as a snapshot image (cheap to fade out).
    await tester.pump();
    expect(find.byType(Lottie), findsNothing);
    expect(find.byType(RawImage), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(finished, 1);
  });

  testWidgets('a stalled frame does not skip the animation', (tester) async {
    var finished = 0;
    await pumpSplash(tester, () => finished++);
    await tester.pump(const Duration(milliseconds: 16));
    final before = progress(tester);

    // Cold-start hitch: one frame arrives 1.5s late.
    await tester.pump(const Duration(milliseconds: 1500));

    final step = progress(tester) - before;
    final maxStep = SplashAnimation.maxFrameStep.inMicroseconds *
        SplashAnimation.speed /
        composition.duration.inMicroseconds;
    // Duration * speed rounds to whole microseconds.
    expect(step, closeTo(maxStep, 1e-6));
    expect(finished, 0);
  });
}
