import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

/// Brand background, matches the Lottie backdrop and the Android launch screen.
const Color kSplashBackground = Color(0xFF202020);

const String _splashAsset = 'assets/animations/splash.json';

/// Loads and parses the splash animation. Call it before `runApp` so the
/// native launch screen covers the loading and the first Flutter frame
/// already shows the animation. Returns null if it can't be loaded.
Future<LottieComposition?> loadSplashComposition() async {
  try {
    final data = await rootBundle.load(_splashAsset);
    return await LottieComposition.fromByteData(data)
        .timeout(const Duration(seconds: 2));
  } catch (e) {
    debugPrint('Splash animation failed to load: $e');
    return null;
  }
}

/// Plays the startup Lottie once and holds its last frame.
/// [onFinished] fires when the last frame is reached.
///
/// Playback is frame-driven: a stalled frame (cold start, shader setup)
/// advances the animation by at most [maxFrameStep] instead of skipping
/// the frames that were missed, so every frame of the animation is shown.
class SplashAnimation extends StatefulWidget {
  const SplashAnimation({
    super.key,
    required this.composition,
    required this.onFinished,
  });

  static const Duration maxFrameStep = Duration(microseconds: 1000000 ~/ 30);

  final LottieComposition composition;
  final VoidCallback onFinished;

  @override
  State<SplashAnimation> createState() => _SplashAnimationState();
}

class _SplashAnimationState extends State<SplashAnimation>
    with TickerProviderStateMixin {
  // Holds the progress for Lottie; it is driven by [_ticker], never by itself.
  late final AnimationController _progress = AnimationController(vsync: this);
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;
  Duration _played = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    var step = elapsed - _lastTick;
    _lastTick = elapsed;
    if (step > SplashAnimation.maxFrameStep) {
      step = SplashAnimation.maxFrameStep;
    }
    _played += step;

    final total = widget.composition.duration.inMicroseconds;
    final t = total == 0 ? 1.0 : _played.inMicroseconds / total;
    _progress.value = t.clamp(0.0, 1.0);

    if (t >= 1) {
      _ticker.stop();
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: kSplashBackground,
      child: Lottie(
        composition: widget.composition,
        controller: _progress,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        frameRate: FrameRate.max,
      ),
    );
  }
}
