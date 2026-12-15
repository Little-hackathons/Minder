import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_block.dart';

/// 22×22 checkbox from the design: grey outline, lime outline with a tick
/// when checked. [checkedColor] recolours the checked state (matrix
/// quadrants use their urgency colour).
class MinderCheckbox extends StatelessWidget {
  const MinderCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.checkedColor = AppColors.primary,
    this.semanticLabel,
    this.hitSize = 44,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color checkedColor;
  final String? semanticLabel;

  /// Touch area around the 22 px box.
  final double hitSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: semanticLabel,
      child: InkResponse(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        radius: 22,
        child: SizedBox.square(
          dimension: hitSize,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: value
                  ? AppIcon(
                      AppIcons.checkboxChecked,
                      key: const ValueKey(true),
                      size: 22,
                      color: checkedColor,
                    )
                  : const AppIcon(
                      AppIcons.checkbox,
                      key: ValueKey(false),
                      size: 22,
                      color: AppColors.grey,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lime duration label next to a task («5 мин»). Grey when the task is done.
class TimeLabel extends StatelessWidget {
  const TimeLabel(this.text, {super.key, this.done = false});

  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      style: context.text.labelAccent.copyWith(
        color: done ? AppColors.grey : AppColors.primary,
      ),
    );
  }
}

/// Two grey bars: the drag handle of a reorderable row.
class DragHandleBars extends StatelessWidget {
  const DragHandleBars({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bar() => Container(
          width: 20,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.grey,
            borderRadius: BorderRadius.circular(3),
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [bar(), const SizedBox(height: 2), bar()],
    );
  }
}

/// «Строка задачи»: checkbox, title, duration right after the title and an
/// optional trailing widget (drag handle, «⋮»). Completed tasks are grey
/// and struck through.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.title,
    required this.done,
    required this.onToggle,
    this.duration,
    this.trailing,
    this.onTap,
    this.leading,
    this.trailingPadding = 20,
  });

  final String title;
  final bool done;
  final ValueChanged<bool>? onToggle;
  final String? duration;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Replaces the checkbox (the matrix «в работе» lightning).
  final Widget? leading;

  /// Space after the trailing widget (0 when it brings its own hit area).
  final double trailingPadding;

  @override
  Widget build(BuildContext context) {
    final titleStyle = context.text.body.copyWith(
      color: done ? AppColors.grey : AppColors.white,
      decoration: done ? TextDecoration.lineThrough : null,
      decorationColor: AppColors.grey,
    );

    return MinderBlock(
      radius: AppRadius.card,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: EdgeInsets.only(left: 6, right: trailingPadding),
          child: Row(
            children: [
              leading ??
                  MinderCheckbox(
                    value: done,
                    onChanged: onToggle,
                    semanticLabel: title,
                  ),
              const SizedBox(width: 7),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  // Text.rich keeps the duration right after the title and
                  // lets it wrap together with a long title.
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: title, style: titleStyle),
                        if (duration != null)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 24),
                              child: TimeLabel(duration!, done: done),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
