import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Makes the screen exactly as wide as the Figma frame (423 logical px), so
/// every screen keeps the design's proportions: on a 360 dp phone one
/// design pixel is drawn with 360/423 of a dp.
///
/// This is a real density change, not a picture transform: the render view
/// gets a larger device pixel ratio and touches are converted with it. So
/// overlays, drag proxies, menus and text selection all line up, unlike a
/// Transform/FittedBox around the app, whose global coordinates would be
/// off by the scale.
///
/// The scale never goes above 1, so tablets get more room instead of a
/// giant UI.
abstract final class DesignScale {
  /// Width of the Figma frames on Page 2.
  static const designWidth = 423.0;

  /// Smallest scale, for very narrow screens.
  static const minScale = 0.7;

  /// Scale for a screen [logicalWidth] dp wide.
  static double scaleFor(double logicalWidth) =>
      (logicalWidth / designWidth).clamp(minScale, 1.0);

  /// Scale for a platform view (from its real density).
  static double scaleForView(ui.FlutterView view) =>
      scaleFor(view.physicalSize.width / view.devicePixelRatio);
}

/// Converts a pointer event from the platform's dp into the scaled dp.
PointerEvent scalePointerEvent(PointerEvent event, double scale) {
  if (scale == 1) return event;
  return event.copyWith(
    position: event.position / scale,
    delta: event.delta / scale,
  );
}

/// App binding that applies [DesignScale] to the render view and to touches.
/// Create it before anything else in `main()`.
class MinderBinding extends WidgetsFlutterBinding {
  MinderBinding._();

  static MinderBinding ensureInitialized() {
    if (_instance == null) MinderBinding._();
    return _instance!;
  }

  static MinderBinding? _instance;

  @override
  void initInstances() {
    super.initInstances();
    _instance = this;
  }

  /// Current scale of the main view.
  double get scale =>
      DesignScale.scaleForView(platformDispatcher.implicitView!);

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final view = renderView.flutterView;
    final physical = BoxConstraints.fromViewConstraints(
      view.physicalConstraints,
    );
    final ratio = view.devicePixelRatio * DesignScale.scaleForView(view);
    return ViewConfiguration(
      physicalConstraints: physical,
      logicalConstraints: physical / ratio,
      devicePixelRatio: ratio,
    );
  }

  @override
  void handlePointerEvent(PointerEvent event) {
    final view = platformDispatcher.view(id: event.viewId);
    super.handlePointerEvent(
      view == null
          ? event
          : scalePointerEvent(event, DesignScale.scaleForView(view)),
    );
  }
}

/// Gives the widgets below a MediaQuery in the scaled units (screen size,
/// insets, keyboard, density). Needed because Flutter builds the MediaQuery
/// from the platform view, which knows nothing about [MinderBinding].
/// Does nothing without [MinderBinding] (tests emulate the scale through the
/// test view's density instead).
class DesignScaleMediaQuery extends StatelessWidget {
  const DesignScaleMediaQuery({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final binding = MinderBinding._instance;
    if (binding == null) return child;
    final media = MediaQuery.of(context);
    final scale = DesignScale.scaleFor(media.size.width);
    if (scale == 1) return child;
    return MediaQuery(
      data: media.copyWith(
        size: media.size / scale,
        devicePixelRatio: media.devicePixelRatio * scale,
        padding: media.padding / scale,
        viewPadding: media.viewPadding / scale,
        viewInsets: media.viewInsets / scale,
        systemGestureInsets: media.systemGestureInsets / scale,
      ),
      child: child,
    );
  }
}
