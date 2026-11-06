import 'package:flutter/painting.dart';

/// Colour tokens from the Figma paint styles (Page 2). Dark theme only.
abstract final class AppColors {
  // ─── Brand ────────────────────────────────────────────────────────────────
  /// «Основной»: lime accent.
  static const primary = Color(0xFFB1B044);

  /// «Затёмнённый»: tab-header plates, secondary buttons, active nav item.
  static const darkened = Color(0xFF272818);

  /// «Серый»: secondary text, completed items, inactive icons.
  static const grey = Color(0xFF7A7A7A);

  /// «Белый»: main text.
  static const white = Color(0xFFD6D5D4);

  /// «Фон блоков»: cards and blocks.
  static const block = Color(0xFF121206);

  /// «Стеклянные блоки»: block colour at 60 %.
  static const glass = Color(0x99121206);

  /// «Тень объектов»: the solid ledge under blocks.
  static const shadow = Color(0xFF2F2A1C);

  /// «Фон»: screen background gradient stops.
  static const backgroundTop = Color(0xFF212121);
  static const backgroundBottom = Color(0xFF121212);

  // ─── Urgency scale (one scale for the whole app) ─────────────────────────
  /// 1 ступень: the hottest.
  static const stage1 = Color(0xFFA64941);

  /// 2 ступень: has to be done soon.
  static const stage2 = Color(0xFFE2835E);

  /// 3 ступень: do it in the near future.
  static const stage3 = Color(0xFFE4E887);

  /// 4 ступень: can wait.
  static const stage4 = Color(0xFF93C074);

  // ─── Legacy aliases ───────────────────────────────────────────────────────
  // The pre-redesign screens still use these names. They point at the new
  // tokens so those screens already pick up the new palette. Removed in
  // phase 4 together with the old screens.
  static const yellow = primary;
  static const yellowDim = darkened;
  static const yellowSubtle = darkened;
  static const darkBg = backgroundBottom;
  static const darkSurface = block;
  static const darkCard = block;
  static const darkCardHover = darkened;
  static const darkBorder = darkened;
  static const darkTextPrimary = white;
  static const darkTextSecondary = grey;
  static const darkTextTertiary = grey;
  static const success = stage4;
  static const successDim = Color(0x1A93C074);
  static const warning = stage2;
  static const warningDim = Color(0x1AE2835E);
  static const error = stage1;
  static const errorDim = Color(0x1AA64941);
  static const priorityHigh = stage1;
  static const priorityHighDim = Color(0x1AA64941);
  static const priorityMedium = stage3;
  static const priorityMediumDim = Color(0x1AE4E887);
  static const priorityLow = stage4;
  static const priorityLowDim = Color(0x1A93C074);
  static const priorityNone = grey;
}

/// The single urgency scale: matrix quadrants, card priorities, board labels
/// and deadlines all use it.
enum Urgency {
  stage1(AppColors.stage1),
  stage2(AppColors.stage2),
  stage3(AppColors.stage3),
  stage4(AppColors.stage4);

  const Urgency(this.color);
  final Color color;
}
