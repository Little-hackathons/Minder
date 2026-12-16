import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';

/// One action of an [ActionPanel].
class PanelAction {
  const PanelAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback onTap;
}

/// «Панель действий»: replaces a row after «⋮» is tapped and shows its
/// actions (Время / Изменить / Удалить). The «⋮» on the right closes it.
class ActionPanel extends StatelessWidget {
  const ActionPanel({
    super.key,
    required this.actions,
    required this.onClose,
    this.color = AppColors.primary,
    this.bordered = false,
  });

  final List<PanelAction> actions;
  final VoidCallback onClose;

  /// Icon and label colour (the matrix panel uses its quadrant colour).
  final Color color;

  /// Outline in [color] (matrix task panel).
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkened,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: bordered ? BorderSide(color: color) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            for (final action in actions)
              Expanded(
                child: InkWell(
                  onTap: action.onTap,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(action.icon, height: 24, color: color),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          action.label,
                          maxLines: 1,
                          style: context.text.body.copyWith(
                            color: color,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            InkWell(
              onTap: onClose,
              child: SizedBox(
                width: 44,
                height: 54,
                child: Center(
                  child: AppIcon(AppIcons.kebab, height: 26, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The «⋮» button that opens an [ActionPanel].
class KebabButton extends StatelessWidget {
  const KebabButton({
    super.key,
    required this.onPressed,
    this.color = AppColors.white,
    this.tooltip,
    this.minHeight = 48,
    this.minWidth = 40,
  });

  final VoidCallback onPressed;
  final Color color;
  final String? tooltip;
  final double minHeight;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: BoxConstraints(minWidth: minWidth, minHeight: minHeight),
      padding: EdgeInsets.zero,
      icon: AppIcon(AppIcons.kebab, height: 26, color: color),
    );
  }
}

/// Swaps a row for its [ActionPanel]: the panel slides in from the right
/// while the row fades out, and slides back out when closed.
class PanelSwitcher extends StatelessWidget {
  const PanelSwitcher({
    super.key,
    required this.open,
    required this.row,
    required this.panel,
  });

  final bool open;
  final Widget row;
  final Widget panel;

  static const _panelKey = ValueKey('panel');
  static const _rowKey = ValueKey('row');

  static const _duration = Duration(milliseconds: 280);
  static const _reverseDuration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    // The incoming child alone sets the height; AnimatedSize turns the
    // height change into a smooth grow / shrink in step with the slide.
    return AnimatedSize(
      duration: _duration,
      reverseDuration: _reverseDuration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: _duration,
        reverseDuration: _reverseDuration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topLeft,
          children: [
            // Leaving children don't take part in sizing.
            for (final child in previous)
              Positioned(top: 0, left: 0, right: 0, child: child),
            if (current != null) current,
          ],
        ),
        transitionBuilder: (child, animation) {
          if (child.key == _panelKey) {
            return SlideTransition(
              position: Tween(
                begin: const Offset(1.05, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          }
          return FadeTransition(opacity: animation, child: child);
        },
        child: open
            ? KeyedSubtree(key: _panelKey, child: panel)
            : KeyedSubtree(key: _rowKey, child: row),
      ),
    );
  }
}
