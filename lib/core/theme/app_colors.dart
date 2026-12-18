import 'package:flutter/painting.dart';

/// Colour tokens from the Figma paint styles (Page 2). Dark theme only.
abstract final class AppColors {
  // ─── Brand ────────────────────────────────────────────────────────────────
  /// «Основной»: lime accent.
  static const primary = Color(0xFFC1CB83);

  /// «Затёмнённый»: tab-header plates, secondary buttons, active nav item.
  static const darkened = Color(0xFF32382D);

  /// «Серый»: secondary text, completed items, inactive icons.
  static const grey = Color(0xFFA2A7A2);

  /// «Белый»: main text.
  static const white = Color(0xFFE4E7E1);

  /// «Фон блоков»: cards and blocks.
  static const block = Color(0xFF222624);

  /// «Стеклянные блоки»: block colour at 60 %.
  static const glass = Color(0x99222624);

  /// «Тень объектов»: the solid ledge under blocks.
  static const shadow = Color(0xFF181B19);

  /// «Фон»: screen background gradient stops.
  static const backgroundTop = Color(0xFF191C1B);
  static const backgroundBottom = Color(0xFF151817);

  // ─── Urgency scale (one scale for the whole app) ─────────────────────────
  /// 1 ступень: the hottest.
  static const stage1 = Color(0xFFB96864);

  /// 2 ступень: has to be done soon.
  static const stage2 = Color(0xFFD79A76);

  /// 3 ступень: do it in the near future.
  static const stage3 = Color(0xFFD6CA86);

  /// 4 ступень: can wait.
  static const stage4 = Color(0xFF90B68C);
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
