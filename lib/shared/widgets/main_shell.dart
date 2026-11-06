import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => _MobileShell(child: child);
}

class _NavItem {
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

const _navItems = [
  _NavItem(
    path: '/home',
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard_rounded,
    label: 'Главная',
  ),
  _NavItem(
    path: '/checklists',
    icon: Icons.checklist_rounded,
    activeIcon: Icons.checklist_rounded,
    label: 'Списки',
  ),
  _NavItem(
    path: '/kanban',
    icon: Icons.view_kanban_outlined,
    activeIcon: Icons.view_kanban_rounded,
    label: 'Доски',
  ),
  _NavItem(
    path: '/eisenhower',
    icon: Icons.grid_view_outlined,
    activeIcon: Icons.grid_view_rounded,
    label: 'Матрица',
  ),
];

// ─── МОБИЛЬНЫЙ — плавающая панель как в Telegram ─────────────────────────────

class _MobileShell extends StatelessWidget {
  final Widget child;
  const _MobileShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final isAndroid = Theme.of(context).platform == TargetPlatform.android;
    final showBottomNav = _shouldShowBottomNav(location);

    int currentIndex = 0;
    for (int i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) {
        currentIndex = i;
        break;
      }
    }

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: showBottomNav
          ? Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: bottomPadding + 12,
              ),
              child: _FloatingNavBar(
                currentIndex: currentIndex,
                showLabels: !isAndroid,
                onTap: (i) => context.go(_navItems[i].path),
              ),
            )
          : null,
    );
  }
}

bool _shouldShowBottomNav(String location) {
  if (location == '/home' ||
      location == '/checklists' ||
      location == '/kanban' ||
      location == '/eisenhower') {
    return true;
  }

  return !(location.startsWith('/checklists/') ||
      location.startsWith('/kanban/') ||
      location == '/settings');
}

class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final bool showLabels;
  final ValueChanged<int> onTap;

  const _FloatingNavBar({
    required this.currentIndex,
    required this.showLabels,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: showLabels ? 64 : 68,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final isActive = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    height: showLabels ? 64 : 68,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.yellowDim
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              AppRadius.full,
                            ),
                          ),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            size: showLabels ? 21 : 26,
                            color: isActive
                                ? AppColors.yellow
                                : AppColors.darkTextSecondary,
                          ),
                        ),
                        if (showLabels) ...[
                          const SizedBox(height: 3),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 220),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                                  isActive ? FontWeight.w600 : FontWeight.w400,
                              color: isActive
                                  ? AppColors.yellow
                                  : AppColors.darkTextSecondary,
                            ),
                            child: Text(item.label),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
