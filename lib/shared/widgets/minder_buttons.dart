import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';

/// Square 54×54 button with an icon: the lime «+» next to a text field or
/// the dark clock button.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.primary = true,
    this.size = 54,
    this.iconSize = 26,
    this.tooltip,
  });

  final AppIcons icon;
  final VoidCallback? onPressed;

  /// Lime plate with a dark icon; otherwise a dark plate with a lime icon.
  final bool primary;
  final double size;
  final double iconSize;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final background = primary ? AppColors.primary : AppColors.darkened;
    final foreground = primary ? AppColors.darkened : AppColors.primary;
    final button = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.button,
      ),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: AppIcon(icon, size: iconSize, color: foreground),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// Wide pill button: «Сбросить список», «Завершить день».
/// Dark plate, lime label; grey label while disabled.
class WideButton extends StatelessWidget {
  const WideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.minWidth = 189,
  });

  final String label;
  final VoidCallback? onPressed;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.block),
        boxShadow: AppShadows.button,
      ),
      child: Material(
        color: AppColors.darkened,
        borderRadius: BorderRadius.circular(AppRadius.block),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth, minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.text.body.copyWith(
                    color: enabled ? AppColors.primary : AppColors.grey,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lime «+» button of empty states (215×54).
class AddButton extends StatelessWidget {
  const AddButton({
    super.key,
    required this.onPressed,
    this.width = 215,
    this.primary = true,
    this.tooltip,
  });

  final VoidCallback onPressed;
  final double width;

  /// Lime plate; otherwise the dark plate used inside dashboard blocks.
  final bool primary;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: primary ? AppColors.primary : AppColors.darkened,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: width,
          height: 54,
          child: Center(
            child: AppIcon(
              AppIcons.plus,
              size: 26,
              color: primary ? AppColors.darkened : AppColors.primary,
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// Text button used in dialogs: Body style, coloured label, no plate.
class DialogTextButton extends StatelessWidget {
  const DialogTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        disabledForegroundColor: AppColors.grey.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: context.text.body,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      child: Text(label),
    );
  }
}
