import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/bottom_nav.dart';
import 'package:minder/shared/widgets/minder_sheet.dart';

/// Wraps every route: the current screen plus the floating bottom
/// navigation on top-level screens.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final tab = NavTab.fromLocation(location);
    // The bar is shown only on the four top-level screens.
    final showNav = tab != null && location == tab.path;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return Stack(
      children: [
        Positioned.fill(child: child),
        if (showNav)
          Positioned(
            // Same side margin as every other block on the screen.
            left: AppSpacing.screenEdge,
            right: AppSpacing.screenEdge,
            bottom: bottom + 16,
            child: MinderBottomNav(
              current: tab,
              onSelect: (tab) => context.go(tab.path),
              onFab: () => showNewElementSheet(context),
              fabTooltip: 'Создать',
            ),
          ),
      ],
    );
  }
}

/// «Новый элемент»: what the FAB creates.
Future<void> showNewElementSheet(BuildContext context) {
  // Creation flows are wired in phase 4; for now each option opens its tab.
  void open(String path) {
    Navigator.of(context, rootNavigator: true).pop();
    context.go(path);
  }

  return showMinderSheet<void>(
    context,
    title: 'Новый элемент',
    children: [
      SheetOption(
        icon: const AppIcon(
          AppIcons.sheetList,
          size: 31,
          color: AppColors.primary,
        ),
        label: 'Список',
        onTap: () => open(NavTab.lists.path),
      ),
      SheetOption(
        icon: const AppIcon(
          AppIcons.sheetKanban,
          size: 31,
          color: AppColors.primary,
        ),
        label: 'Доска канбан',
        onTap: () => open(NavTab.kanban.path),
      ),
      SheetOption(
        icon: const AppIcon(
          AppIcons.sheetMatrix,
          size: 31,
          color: AppColors.primary,
        ),
        label: 'Задача матрицы',
        onTap: () => open(NavTab.matrix.path),
      ),
    ],
  );
}
