import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';

/// A still landscape once the short opening transition has settled.
class DayLandscape extends StatelessWidget {
  const DayLandscape({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = motionTime(context, 540);
    return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: RepaintBoundary(
            child: TweenAnimationBuilder<double>(
          tween: Tween(begin: duration == Duration.zero ? 1.0 : 0.0, end: 1.0),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: child,
          builder: (_, value, content) =>
              CustomPaint(painter: _Valley(value), child: content),
        )));
  }
}

class _Valley extends CustomPainter {
  const _Valley(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bounds = Offset.zero & size;
    final paint = Paint();
    canvas.drawRect(
        bounds,
        paint
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xff547378), Color(0xff99aba0), Color(0xffefbc88)],
              stops: [0, .4, .82]).createShader(bounds));
    final sun = Offset(.73 * w, (.375 + .08 * (1 - progress)) * h);
    canvas.drawCircle(
        sun,
        h,
        paint
          ..shader = const RadialGradient(colors: [
            Color(0xffffd79c),
            Color(0x77ffbe79),
            Color(0x00ffbe79)
          ]).createShader(Rect.fromCircle(center: sun, radius: h)));
    paint.shader = null;
    canvas.drawCircle(sun, .137 * h, paint..color = const Color(0xffffedbc));
    // Each ridge starts at the left edge. Smaller peaks break the skyline.
    void ridge(List<double> points, Color color, int seed, {double trees = 0}) {
      final noise = math.Random(seed);
      final path = Path()..moveTo(0, h);
      final step = w / (points.length - 1);
      paint.color = color;
      for (int i = 0; i < points.length - 1; i++) {
        for (double d = 0; d < step; d += 2) {
          final x = step * i + d;
          final y = h * (points[i] + (points[i + 1] - points[i]) * d / step) +
              math.sin(x / 11 + seed) * 2 +
              math.sin(x / 4) * .9 +
              noise.nextDouble() * 2;
          path.lineTo(x, y);
          if (trees > 0 && noise.nextDouble() < .55) {
            final height = trees * (.2 + noise.nextDouble() * .8);
            final r = height * .19;
            path
              ..lineTo(x - r, y + 2)
              ..lineTo(x, y - height)
              ..lineTo(x + r, y + 2)
              ..lineTo(x, y + 2);
          }
        }
      }
      path
        ..lineTo(w, points.last * h)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, paint);
    }

    ridge([
      .42,
      .45,
      .39,
      .48,
      .34,
      .46,
      .28,
      .42,
      .51,
      .43,
      .5,
      .56,
      .49,
      .37,
      .44,
      .32,
      .26
    ], const Color(0xff818f83), 5);
    ridge([
      .5,
      .36,
      .48,
      .53,
      .38,
      .51,
      .57,
      .68,
      .62,
      .53,
      .42,
      .49
    ], const Color(0xff556f69), 11, trees: 5);
    ridge([
      .66,
      .53,
      .46,
      .39,
      .56,
      .64,
      .78,
      .73,
      .6,
      .48,
      .32
    ], const Color(0xff365854), 15, trees: 11);
    ridge([
      .41,
      .38,
      .54,
      .49,
      .53,
      .65,
      .74,
      .86,
      .85,
      .74,
      .63
    ], const Color(0xff263f3e), 21, trees: 18);
    ridge([
      .6,
      .59,
      .69,
      .83,
      .91,
      1.02,
      .97,
      .88,
      .73
    ], const Color(0xff1e3232), 31, trees: 28);
    // Silhouettes of swifts.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xff354a46);
    for (final (x, y, r) in [
      (.80, .24, 6.0),
      (.82, .19, 4.0),
      (.83, .29, 3.0)
    ]) {
      canvas.drawPath(
          Path()
            ..moveTo(w * x - r, h * y)
            ..quadraticBezierTo(w * x - 2, h * y, w * x, h * y + r * .5)
            ..quadraticBezierTo(
                w * x + 2, h * y - r * .15, w * x + r, h * y - r * .23),
          paint);
    }
    canvas.drawRect(
        bounds,
        paint
          ..style = PaintingStyle.fill
          ..shader = const LinearGradient(
              colors: [Color(0xff253433), Color(0xf7263836), Color(0x00263936)],
              stops: [0, .28, .68]).createShader(bounds));
  }

  @override
  bool shouldRepaint(_Valley oldDelegate) => progress != oldDelegate.progress;
}
