import 'package:minder/shared/widgets/minder_scaffold.dart';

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

/// Thumb navigation stays above the system gesture area.
class MinderBottomNav extends StatelessWidget {
  const MinderBottomNav(
      {super.key,
      required this.current,
      required this.onSelect,
      required this.onFab,
      this.fabTooltip});
  final NavTab? current;
  final ValueChanged<NavTab> onSelect;
  final VoidCallback onFab;
  final String? fabTooltip;
  static const height = AppSpacing.bottomNavHeight;

  @override
  Widget build(BuildContext context) {
    Widget item(NavTab tab, IconData icon) {
      final selected = tab == current;
      final label = tab.label(context.l10n);
      final color = selected ? AppColors.primary : AppColors.grey;
      return Expanded(
          child: Semantics(
              button: true,
              selected: selected,
              label: label,
              child: ExcludeSemantics(
                  child: InkWell(
                      onTap: () => onSelect(tab),
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                                duration: motionTime(context, 170),
                                curve: Curves.easeOutCubic,
                                height: 32,
                                width: selected ? 54 : 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    color: selected
                                        ? AppColors.darkened
                                        : Colors.transparent),
                                child: Icon(icon, color: color, size: 23)),
                            const SizedBox(height: 3),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(label,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: color))),
                          ])))));
    }

    return Material(
        color: AppColors.block,
        elevation: 6,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.white10),
            borderRadius: BorderRadius.circular(25)),
        child: SizedBox(
            height: height,
            child: Row(children: [
              item(NavTab.home, Icons.home_outlined),
              item(NavTab.lists, Icons.checklist_rounded),
              IconButton.filled(
                  onPressed: onFab,
                  tooltip: fabTooltip,
                  style: IconButton.styleFrom(
                      fixedSize: const Size.square(56),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18))),
                  icon: const Icon(Icons.add_rounded, size: 30)),
              item(NavTab.kanban, Icons.view_kanban_outlined),
              item(NavTab.matrix, Icons.grid_view_rounded),
            ])));
  }
}
