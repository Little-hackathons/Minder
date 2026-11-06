import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';

/// Sun (Figma «Солнце»: a 55 px circle and eight 15×9 rays with radius 3,
/// 3 px away from it) or moon for the active list window on the home screen.
/// The moon is not in the design; it reuses the sun's shapes so the two
/// read as a pair.
class SkyIcon extends StatelessWidget {
  const SkyIcon({super.key, required this.daytime, this.size = 91});

  final bool daytime;

  /// Outer size; the design's sun is 91 px across with its rays.
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: daytime ? const _SunPainter() : const _MoonPainter(),
      ),
    );
  }
}

const _designSize = 91.0;

class _SunPainter extends CustomPainter {
  const _SunPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _designSize;
    canvas
      ..save()
      ..scale(scale);
    final paint = Paint()..color = AppColors.primary;
    const center = Offset(_designSize / 2, _designSize / 2);
    canvas.drawCircle(center, 27.5, paint);

    for (var i = 0; i < 8; i++) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(i * math.pi / 4)
        ..drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(30.5, -4.5, 15, 9),
            const Radius.circular(3),
          ),
          paint,
        )
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SunPainter oldDelegate) => false;
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _designSize;
    canvas
      ..save()
      ..scale(scale);
    final paint = Paint()..color = AppColors.primary;

    // Crescent: a 30 px disc minus a shifted disc of the same size.
    const center = Offset(42, 49);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: 30)),
      Path()
        ..addOval(
          Rect.fromCircle(center: center.translate(17, -13), radius: 26),
        ),
    );
    canvas.drawPath(moon, paint);

    // Two sparkles made of the sun's rounded rays.
    void sparkle(Offset at, double length) {
      for (final angle in [0.0, math.pi / 2]) {
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..rotate(angle)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: length, height: 5),
              const Radius.circular(2.5),
            ),
            paint,
          )
          ..restore();
      }
    }

    sparkle(const Offset(72, 18), 17);
    sparkle(const Offset(80, 44), 11);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonPainter oldDelegate) => false;
}
