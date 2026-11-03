import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasion/core/theme/app_theme.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 700;
    return isDesktop ? _DesktopShell(child: child) : _MobileShell(child: child);
  }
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
    path: '/today',
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard_rounded,
    label: 'Сегодня',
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

// ─── ДЕСКТОП ─────────────────────────────────────────────────────────────────

class _DesktopShell extends StatelessWidget {
  final Widget child;
  const _DesktopShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          SizedBox(
            width: 240,
            child: Container(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Image.asset(
                            'assets/images/minder_logo.png',
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Minder',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      children: _navItems.map((item) {
                        final isActive = location.startsWith(item.path);
                        return _DesktopNavTile(
                          item: item,
                          isActive: isActive,
                          onTap: () => context.go(item.path),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _DesktopNavTile extends StatefulWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _DesktopNavTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_DesktopNavTile> createState() => _DesktopNavTileState();
}

class _DesktopNavTileState extends State<_DesktopNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color bgColor = Colors.transparent;
    if (widget.isActive) {
      bgColor = AppColors.yellowDim;
    } else if (_hovered) {
      bgColor = isDark
          ? AppColors.darkCard
          : AppColors.lightBorder.withValues(alpha: 0.5);
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppColors.yellow.withValues(alpha: 0.10),
                      blurRadius: 14,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Icon(
                widget.isActive ? widget.item.activeIcon : widget.item.icon,
                size: 19,
                color: widget.isActive
                    ? AppColors.yellow
                    : theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              const SizedBox(width: 12),
              Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      widget.isActive ? FontWeight.w600 : FontWeight.w400,
                  color: widget.isActive
                      ? AppColors.yellow
                      : theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
  if (location == '/today' ||
      location == '/checklists' ||
      location == '/kanban' ||
      location == '/eisenhower') {
    return true;
  }

  return !(location.startsWith('/checklists/') ||
      location.startsWith('/kanban/'));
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: showLabels ? 64 : 68,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.38)
                : Colors.white.withValues(alpha: 0.46),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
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
                                : isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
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
                                  : isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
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

