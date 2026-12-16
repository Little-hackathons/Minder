import 'package:flutter/material.dart';

/// Lists spring back at their ends instead of Android's stretch.
///
/// The stretch draws the whole list through an image filter, i.e. into an
/// offscreen layer, which cost 25–30 ms frames at the start of every
/// overscroll on the S22. The spring only moves the content.
class MinderScrollBehavior extends MaterialScrollBehavior {
  const MinderScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) =>
      child;
}
