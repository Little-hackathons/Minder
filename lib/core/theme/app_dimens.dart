import 'package:flutter/painting.dart';
import 'package:minder/core/theme/app_colors.dart';

/// Corner radii from the Figma frames.
abstract final class AppRadius {
  /// Settings button, logo.
  static const double button = 10;

  /// Task rows, small cards, nav item, square buttons, action panel.
  static const double card = 11;

  /// Blocks, tab headers, wide buttons, text fields.
  static const double block = 23;

  /// Dialogs and the bottom navigation bar.
  static const double dialog = 30;

  /// Top corners of bottom sheets.
  static const double sheet = 46;

  // Legacy names used by the pre-redesign screens (removed in phase 4).
  static const double xs = 8;
  static const double sm = card;
  static const double md = card;
  static const double lg = block;
  static const double xl = dialog;
  static const double full = 100;
}

/// Shadows from the Figma effects.
abstract final class AppShadows {
  /// «Тень объектов»: a solid ledge 4 px below a block, no blur.
  static const block = [
    BoxShadow(color: AppColors.shadow, offset: Offset(0, 4)),
  ];

  /// Ledge under buttons that sit on a block.
  static const button = [
    BoxShadow(color: AppColors.block, offset: Offset(0, 4)),
  ];

  /// Glow around the logo in the header.
  static const logo = [
    BoxShadow(color: AppColors.shadow, blurRadius: 3, spreadRadius: 2),
  ];
}

/// Recurring spacing values.
abstract final class AppSpacing {
  /// Side margin of blocks on a screen (9 px in a 423 px frame).
  static const double screenEdge = 9;

  /// Vertical gap between rows of a list.
  static const double rowGap = 9;

  /// Gap between blocks on the dashboard (27 px in the design).
  static const double blockGap = 27;

  /// Space the floating bottom navigation takes over the content.
  static const double bottomNavHeight = 79;
}
