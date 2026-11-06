import 'package:flutter/widgets.dart';

/// Lays the app out as if the screen were exactly as wide as the Figma frame
/// (423 px) and scales the result to the real width, so every screen keeps
/// the design's proportions: on a 360 dp phone the whole UI is drawn at
/// 360/423 ≈ 0.85.
///
/// Text and icons stay sharp (the canvas is transformed, not a bitmap).
/// Insets, keyboard and touches are converted to the same scale through the
/// MediaQuery below. The scale never goes above 1, so tablets get more room
/// instead of a giant UI.
class DesignScale extends StatelessWidget {
  const DesignScale({super.key, required this.child});

  final Widget child;

  /// Width of the Figma frames on Page 2.
  static const designWidth = 423.0;

  /// Smallest scale, for very narrow screens.
  static const minScale = 0.7;

  static double scaleFor(double screenWidth) =>
      (screenWidth / designWidth).clamp(minScale, 1.0);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final scale = scaleFor(media.size.width);
    if ((scale - 1).abs() < 0.001) return child;

    final logical = media.size / scale;
    return MediaQuery(
      data: media.copyWith(
        size: logical,
        devicePixelRatio: media.devicePixelRatio * scale,
        padding: media.padding / scale,
        viewPadding: media.viewPadding / scale,
        viewInsets: media.viewInsets / scale,
        systemGestureInsets: media.systemGestureInsets / scale,
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: logical.width,
          height: logical.height,
          child: child,
        ),
      ),
    );
  }
}
