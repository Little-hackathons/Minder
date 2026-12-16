import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/app_icon.dart';

/// Top-level destinations of the bottom navigation, left to right.
enum NavTab {
  home('/home', AppIcons.navHome),
  lists('/checklists', AppIcons.navLists),
  kanban('/kanban', AppIcons.navKanban),
  matrix('/eisenhower', AppIcons.navMatrix);

  const NavTab(this.path, this.icon);
  final String path;
  final AppIcons icon;

  /// Accessibility label (the bar itself has no captions).
  String label(AppLocalizations l10n) => switch (this) {
        NavTab.home => l10n.navHome,
        NavTab.lists => l10n.navLists,
        NavTab.kanban => l10n.navKanban,
        NavTab.matrix => l10n.navMatrix,
      };

  static NavTab? fromLocation(String location) {
    for (final tab in values) {
      if (location == tab.path || location.startsWith('${tab.path}/')) {
        return tab;
      }
    }
    return null;
  }
}

/// «Нижняя панель»: a floating glass bar with four tabs and the lime FAB in
/// the middle (Figma component set 18:117).
class MinderBottomNav extends StatelessWidget {
  const MinderBottomNav({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onFab,
    this.fabTooltip,
  });

  final NavTab? current;
  final ValueChanged<NavTab> onSelect;
  final VoidCallback onFab;
  final String? fabTooltip;

  static const height = AppSpacing.bottomNavHeight;

  @override
  Widget build(BuildContext context) {
    final slots = <Widget>[
      _NavItem(tab: NavTab.home, current: current, onSelect: onSelect),
      _NavItem(tab: NavTab.lists, current: current, onSelect: onSelect),
      _Fab(onPressed: onFab, tooltip: fabTooltip),
      _NavItem(tab: NavTab.kanban, current: current, onSelect: onSelect),
      _NavItem(tab: NavTab.matrix, current: current, onSelect: onSelect),
    ];

    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.dialog),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: const ColoredBox(color: AppColors.glass),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.5),
            child: Row(
              children: [for (final slot in slots) Expanded(child: slot)],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.current,
    required this.onSelect,
  });

  final NavTab tab;
  final NavTab? current;
  final ValueChanged<NavTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final active = tab == current;
    return Center(
      child: Semantics(
        selected: active,
        button: true,
        label: tab.label(context.l10n),
        child: Material(
          color: active ? AppColors.darkened : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelect(tab),
            child: SizedBox(
              // ~20 % larger than the Figma item, in step with the
              // rest of the scaled UI.
              width: 64,
              height: 50,
              child: Center(
                child: AppIcon(
                  tab.icon,
                  size: 27,
                  color: active ? AppColors.primary : AppColors.grey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Fab extends StatelessWidget {
  const _Fab({required this.onPressed, this.tooltip});

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    // 58×85 and 6 px taller than the bar at the top, as in the design.
    return OverflowBox(
      maxWidth: 58,
      minWidth: 58,
      maxHeight: 85,
      minHeight: 85,
      alignment: const Alignment(0, 0.15),
      child: Tooltip(
        message: tooltip ?? '',
        child: Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.block),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: const Center(
              child:
                  AppIcon(AppIcons.plus, size: 30, color: AppColors.darkened),
            ),
          ),
        ),
      ),
    );
  }
}
