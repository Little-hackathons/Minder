import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/data/actions.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/bottom_nav.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/minder_sheet.dart';

/// Wraps every route: the current screen plus the floating bottom
/// navigation on top-level screens.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final tab = NavTab.fromLocation(location);
    // The bar is shown on the four top-level screens and, as in the design,
    // on a matrix quadrant and on «Девять дел».
    final showNav = tab != null &&
        (location == tab.path ||
            location.startsWith('/eisenhower/q/') ||
            location == '/home/nine');
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return Stack(
      children: [
        // One fixed background for the transparent tab screens, which
        // slide over it (other screens paint their own).
        const Positioned.fill(child: MinderBackground()),
        // Own layer for the screen: a ripple or a state change in the bar
        // doesn't repaint the screen, and the screen's own repaints don't
        // repaint the bar's widgets.
        Positioned.fill(child: RepaintBoundary(child: child)),
        if (showNav)
          Positioned(
            // Same side margin as every other block on the screen.
            left: AppSpacing.screenEdge,
            right: AppSpacing.screenEdge,
            bottom: bottom + 16,
            child: MinderBottomNav(
              current: tab,
              onSelect: (tab) => context.go(tab.path),
              onFab: () => showNewElementSheet(context, ref),
              fabTooltip: context.l10n.navCreate,
            ),
          ),
      ],
    );
  }
}

/// «Новый элемент»: what the FAB creates.
Future<void> showNewElementSheet(BuildContext context, WidgetRef ref) {
  /// Closes the sheet, then runs [flow] with the screen's context.
  void then(Future<void> Function() flow) {
    popSheet<void>(context);
    flow();
  }

  return showMinderSheet<void>(
    context,
    title: context.l10n.newElementTitle,
    children: [
      SheetOption(
        icon: const AppIcon(
          AppIcons.sheetList,
          size: 31,
          color: AppColors.primary,
        ),
        label: context.l10n.newElementList,
        onTap: () => then(() => CreateFlows.list(context, ref)),
      ),
      SheetOption(
        icon: const AppIcon(
          AppIcons.sheetKanban,
          size: 31,
          color: AppColors.primary,
        ),
        label: context.l10n.newElementBoard,
        onTap: () => then(() => CreateFlows.board(context, ref)),
      ),
      SheetOption(
        icon: const AppIcon(
          AppIcons.sheetMatrix,
          size: 31,
          color: AppColors.primary,
        ),
        label: context.l10n.newElementMatrixTask,
        onTap: () => then(() => MatrixFlows.createFromFab(context, ref)),
      ),
    ],
  );
}
