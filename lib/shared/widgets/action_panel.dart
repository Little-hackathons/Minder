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
  });

  final VoidCallback onPressed;
  final Color color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 48),
      padding: EdgeInsets.zero,
      icon: AppIcon(AppIcons.kebab, height: 26, color: color),
    );
  }
}
