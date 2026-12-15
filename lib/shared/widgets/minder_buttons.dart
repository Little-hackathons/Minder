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
        // The design's label boxes are 81 px wide, centred text.
        minimumSize: const Size(81 + 32, 46),
        textStyle: context.text.body,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      child: Text(label),
    );
  }
}

/// One option of a [MinderSegmented].
class Segment<T> {
  const Segment({
    required this.value,
    required this.label,
    this.selectedColor = AppColors.primary,
    this.flex = 1,
  });

  final T value;
  final String label;

  /// Fill of the segment when it is chosen.
  final Color selectedColor;

  /// Relative width.
  final int flex;
}

/// Segmented control from the card screen (Figma 177:389): dark segments
/// separated by 2 px gaps, the chosen one filled with its colour.
class MinderSegmented<T> extends StatelessWidget {
  const MinderSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final List<Segment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            for (var i = 0; i < segments.length; i++) ...[
              if (i > 0)
                const SizedBox(
                  width: 2,
                  child: ColoredBox(color: AppColors.block),
                ),
              Expanded(
                flex: segments[i].flex,
                child: _segment(context, segments[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, Segment<T> s) {
    final selected = s.value == value;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? s.selectedColor : AppColors.darkened,
        child: InkWell(
          onTap: () => onChanged(s.value),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  s.label,
                  style: context.text.body.copyWith(
                    color: selected ? AppColors.block : AppColors.white,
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
