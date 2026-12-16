import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

/// Plays the startup Lottie once, [speed] times faster than authored, and
/// holds its last frame. [onFinished] fires when the last frame is reached.
///
/// The held frame is swapped for a snapshot image before [onFinished], so
/// the fade-out that follows fades one image: the opacity goes straight
/// onto the image draw. Fading the live Lottie needed an offscreen layer
/// over its own layers and dropped the fade to ~40 fps on the S22.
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

  /// Playback speed: the 2 s animation runs in ~1.33 s.
  static const double speed = 1.5;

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

  final _boundary = GlobalKey();

  /// Snapshot of the last frame, shown instead of the Lottie once played.
  ui.Image? _snapshot;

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
    _played += step * SplashAnimation.speed;

    final total = widget.composition.duration.inMicroseconds;
    final t = total == 0 ? 1.0 : _played.inMicroseconds / total;
    _progress.value = t.clamp(0.0, 1.0);

    if (t >= 1) {
      _ticker.stop();
      // The last frame was just laid out but not painted yet: snapshot it
      // after this frame.
      SchedulerBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  void _finish() {
    if (!mounted) return;
    // Post-frame: the last frame has been painted into the boundary.
    final boundary =
        _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    try {
      if (boundary != null) {
        final image = boundary.toImageSync(
          pixelRatio: MediaQuery.devicePixelRatioOf(context),
        );
        setState(() => _snapshot = image);
      }
    } catch (e) {
      // Without a snapshot the live Lottie simply stays: same look.
      debugPrint('Splash snapshot failed: $e');
    } finally {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _progress.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    if (snapshot != null) {
      return RawImage(image: snapshot, fit: BoxFit.fill);
    }
    return RepaintBoundary(
      key: _boundary,
      child: ColoredBox(
        color: kSplashBackground,
        child: Lottie(
          composition: widget.composition,
          controller: _progress,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          frameRate: FrameRate.max,
        ),
      ),
    );
  }
}
