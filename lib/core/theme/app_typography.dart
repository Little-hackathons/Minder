import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_colors.dart';

/// Text styles from the Figma text styles, kept in the theme so widgets
/// read them with `context.text.body` instead of hard-coding sizes.
///
/// Colours default to the main text colour; widgets recolour with
/// `copyWith(color: ...)` where the design uses another token.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.display,
    required this.titleScreen,
    required this.titleSection,
    required this.titleObject,
    required this.body,
    required this.bodyCard,
    required this.labelAccent,
    required this.labelTag,
    required this.number,
    required this.caption,
  });

  /// Display/Совет: Onest SemiBold 36/40.
  final TextStyle display;

  /// Title/Экран: Onest Regular 24/30.
  final TextStyle titleScreen;

  /// Title/Секция: Onest SemiBold 24/30.
  final TextStyle titleSection;

  /// Title/Объект: Onest Regular 22/28.
  final TextStyle titleObject;

  /// Body/Основной: Onest Regular 20/26. Tasks, buttons, menu items.
  final TextStyle body;

  /// Body/Карточка: Onest Regular 16/20. Compact kanban cards.
  final TextStyle bodyCard;

  /// Label/Акцент: Onest Medium 16/20. Time, subtitles.
  final TextStyle labelAccent;

  /// Label/Тег: Onest Medium 16/20. Tags.
  final TextStyle labelTag;

  /// Number: Onest SemiBold 24/28. Counters.
  final TextStyle number;

  /// Caption: Onest Regular 14/18. Descriptions, dates.
  final TextStyle caption;

  /// The one design font family (see pubspec.yaml).
  static const fontFamily = 'Onest';
  static const _text = fontFamily;
  static const _accent = fontFamily;

  static TextStyle _style(
    String family,
    FontWeight weight,
    double size,
    double lineHeight,
  ) {
    return TextStyle(
      fontFamily: family,
      fontWeight: weight,
      fontSize: size,
      height: lineHeight / size,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: 0,
      color: AppColors.white,
    );
  }

  static final standard = AppTypography(
    display: _style(_text, FontWeight.w600, 36, 40),
    titleScreen: _style(_text, FontWeight.w400, 24, 30),
    titleSection: _style(_text, FontWeight.w600, 24, 30),
    titleObject: _style(_text, FontWeight.w400, 22, 28),
    body: _style(_text, FontWeight.w400, 20, 26),
    bodyCard: _style(_text, FontWeight.w400, 16, 20),
    labelAccent: _style(_accent, FontWeight.w500, 16, 20),
    labelTag: _style(_text, FontWeight.w500, 16, 20),
    number: _style(_accent, FontWeight.w600, 24, 28),
    caption: _style(_text, FontWeight.w400, 14, 18),
  );

  /// Material equivalents, so stock widgets (dialogs, fields, snack bars)
  /// already use the design fonts.
  TextTheme toTextTheme() {
    return TextTheme(
      displaySmall: display,
      headlineSmall: titleScreen,
      titleLarge: titleSection,
      titleMedium: titleObject,
      bodyLarge: body,
      bodyMedium: bodyCard,
      bodySmall: caption,
      labelLarge: body,
      labelMedium: labelTag,
      labelSmall: caption,
    );
  }

  @override
  AppTypography copyWith({
    TextStyle? display,
    TextStyle? titleScreen,
    TextStyle? titleSection,
    TextStyle? titleObject,
    TextStyle? body,
    TextStyle? bodyCard,
    TextStyle? labelAccent,
    TextStyle? labelTag,
    TextStyle? number,
    TextStyle? caption,
  }) {
    return AppTypography(
      display: display ?? this.display,
      titleScreen: titleScreen ?? this.titleScreen,
      titleSection: titleSection ?? this.titleSection,
      titleObject: titleObject ?? this.titleObject,
      body: body ?? this.body,
      bodyCard: bodyCard ?? this.bodyCard,
      labelAccent: labelAccent ?? this.labelAccent,
      labelTag: labelTag ?? this.labelTag,
      number: number ?? this.number,
      caption: caption ?? this.caption,
    );
  }

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    return AppTypography(
      display: TextStyle.lerp(display, other.display, t)!,
      titleScreen: TextStyle.lerp(titleScreen, other.titleScreen, t)!,
      titleSection: TextStyle.lerp(titleSection, other.titleSection, t)!,
      titleObject: TextStyle.lerp(titleObject, other.titleObject, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyCard: TextStyle.lerp(bodyCard, other.bodyCard, t)!,
      labelAccent: TextStyle.lerp(labelAccent, other.labelAccent, t)!,
      labelTag: TextStyle.lerp(labelTag, other.labelTag, t)!,
      number: TextStyle.lerp(number, other.number, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
    );
  }
}

extension AppTypographyContext on BuildContext {
  /// The design text styles: `context.text.body`.
  AppTypography get text =>
      Theme.of(this).extension<AppTypography>() ?? AppTypography.standard;
}
