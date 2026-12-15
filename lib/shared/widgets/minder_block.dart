import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';

/// «Блок»: a dark card with the solid shadow ledge underneath.
///
/// With [onTap] the whole block is tappable with an ink ripple.
class MinderBlock extends StatelessWidget {
  const MinderBlock({
    super.key,
    required this.child,
    this.onTap,
    this.radius = AppRadius.block,
    this.color = AppColors.block,
    this.borderColor,
    this.borderWidth = 1,
    this.shadow = true,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final Color color;
  final Color? borderColor;
  final double borderWidth;
  final bool shadow;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!, width: borderWidth),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? AppShadows.block : null,
      ),
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Tab-like section header with the «Затёмнённый» plate.
///
/// [fullWidth] stretches the plate across the block (both top corners
/// rounded); otherwise the plate hugs the title and its bottom-right corner
/// is rounded, like a folder tab. [chevron] adds the «>» hint right after
/// the title.
class SectionTab extends StatelessWidget {
  const SectionTab({
    super.key,
    required this.title,
    this.chevron = false,
    this.fullWidth = false,
    this.outerRadius = AppRadius.block,
    this.color = AppColors.darkened,
    this.textColor = AppColors.primary,
    this.height = 36,
    this.titleStyle,
  });

  final String title;
  final bool chevron;
  final bool fullWidth;

  /// Radius of the corner shared with the parent block or dialog.
  final double outerRadius;
  final Color color;
  final Color textColor;
  final double height;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final style = (titleStyle ?? context.text.titleSection).copyWith(
      color: textColor,
    );
    final radius = fullWidth
        ? BorderRadius.vertical(top: Radius.circular(outerRadius))
        : BorderRadius.only(
            topLeft: Radius.circular(outerRadius),
            bottomRight: const Radius.circular(AppRadius.block),
          );

    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        // Narrow tabs shrink the title a little instead of cutting it.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(title, style: style, maxLines: 1),
          ),
        ),
        if (chevron) ...[
          const SizedBox(width: 10),
          const AppIcon(AppIcons.chevronRight, size: 12, color: AppColors.grey),
        ],
      ],
    );

    return Align(
      alignment: Alignment.topLeft,
      widthFactor: fullWidth ? null : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(color: color, borderRadius: radius),
        // No `alignment` here: a Container with alignment expands to the
        // full available width, and the tab must hug its title.
        padding: const EdgeInsets.only(left: 21, right: 16),
        child: content,
      ),
    );
  }
}

/// Badge in the bottom-left corner of a block («1/9 завершено»,
/// «3/7 в работе»): top-right and bottom-left corners rounded.
class CornerBadge extends StatelessWidget {
  const CornerBadge({
    super.key,
    required this.label,
    this.color = AppColors.primary,
    this.textColor = AppColors.block,
    this.textStyle,
    this.height = 36,
  });

  final String label;
  final Color color;
  final Color textColor;
  final TextStyle? textStyle;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(AppRadius.block),
          bottomLeft: Radius.circular(AppRadius.block),
        ),
      ),
      // Center with widthFactor 1 hugs the label instead of stretching.
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (textStyle ?? context.text.body).copyWith(color: textColor),
        ),
      ),
    );
  }
}

/// Section title sitting on a 2 px line across the block: a plate with
/// rounded top corners («Приоритет» on the card screen, «Одно большое» in
/// «Девять дел»).
class LineSectionTab extends StatelessWidget {
  const LineSectionTab({
    super.key,
    required this.title,
    this.indent = 32,
    this.textInset = 4,
  });

  final String title;

  /// Distance from the block's left edge to the plate.
  final double indent;

  /// Space between the plate's left edge and the title.
  final double textInset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.only(left: indent),
            padding: EdgeInsets.fromLTRB(textInset, 3, 18, 3),
            decoration: const BoxDecoration(
              color: AppColors.darkened,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
            child: Text(
              title,
              style: context.text.titleSection.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        Container(height: 2, color: AppColors.darkened),
      ],
    );
  }
}
