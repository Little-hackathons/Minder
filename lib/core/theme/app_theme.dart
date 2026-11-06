import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_colors.dart';
import 'package:minder/core/theme/app_dimens.dart';
import 'package:minder/core/theme/app_typography.dart';

export 'package:minder/core/theme/app_colors.dart';
export 'package:minder/core/theme/app_dimens.dart';
export 'package:minder/core/theme/app_typography.dart';

/// The app theme. Dark only: the design has no light variant.
abstract final class AppTheme {
  static ThemeData dark() {
    final typography = AppTypography.standard;
    final textTheme = typography.toTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'NexaText',
      // New screens paint the gradient themselves (MinderScaffold); this
      // flat colour is what the old screens show until phase 4.
      scaffoldBackgroundColor: AppColors.backgroundBottom,
      canvasColor: AppColors.block,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.darkened,
        secondary: AppColors.primary,
        onSecondary: AppColors.darkened,
        surface: AppColors.block,
        onSurface: AppColors.white,
        surfaceContainerHighest: AppColors.darkened,
        outline: AppColors.darkened,
        error: AppColors.stage1,
        onError: AppColors.white,
      ),
      textTheme: textTheme,
      extensions: [typography],
      splashFactory: InkRipple.splashFactory,
      splashColor: AppColors.primary.withValues(alpha: 0.12),
      highlightColor: AppColors.primary.withValues(alpha: 0.06),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: typography.titleScreen,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.block,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog),
        ),
        titleTextStyle: typography.titleSection.copyWith(
          color: AppColors.primary,
        ),
        contentTextStyle: typography.body,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.block,
        modalBackgroundColor: AppColors.block,
        elevation: 0,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        hintStyle: typography.body.copyWith(color: AppColors.grey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),
        border: _fieldBorder(AppColors.primary),
        enabledBorder: _fieldBorder(AppColors.primary),
        focusedBorder: _fieldBorder(AppColors.primary),
        errorBorder: _fieldBorder(AppColors.stage1),
        focusedErrorBorder: _fieldBorder(AppColors.stage1),
        errorStyle: typography.caption.copyWith(color: AppColors.stage1),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withValues(alpha: 0.35),
        selectionHandleColor: AppColors.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkened,
        contentTextStyle: typography.bodyCard,
        actionTextColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkened,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.darkened,
        elevation: 0,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(AppColors.darkened),
        side: const BorderSide(color: AppColors.grey, width: 2),
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.block),
      borderSide: BorderSide(color: color, width: 2),
    );
  }
}
