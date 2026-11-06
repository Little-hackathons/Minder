import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/features/home/home_screen.dart';
import 'package:minder/features/nine/nine_screen.dart';
import 'package:minder/features/settings/design_gallery_screen.dart';
import 'package:minder/features/settings/settings_screen.dart';
import 'package:minder/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:minder/features/checklists/presentation/screens/checklist_detail_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_board_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_card_screen.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/features/eisenhower/presentation/screens/eisenhower_screen.dart';
import 'package:minder/features/eisenhower/presentation/screens/quadrant_screen.dart';
import 'package:minder/shared/widgets/main_shell.dart';

final router = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (c, s) => _fade(const HomeScreen()),
          routes: [
            GoRoute(
              path: 'nine',
              pageBuilder: (c, s) => _slide(const NineScreen()),
            ),
          ],
        ),
        GoRoute(
          path: '/checklists',
          pageBuilder: (c, s) => _fade(const ChecklistsScreen()),
          routes: [
            GoRoute(
              path: ':uid',
              pageBuilder: (c, s) => _slide(
                ChecklistDetailScreen(uid: s.pathParameters['uid']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/kanban',
          pageBuilder: (c, s) => _fade(const KanbanScreen()),
          routes: [
            GoRoute(
              path: ':boardUid',
              pageBuilder: (c, s) => _slide(
                KanbanBoardScreen(boardUid: s.pathParameters['boardUid']!),
              ),
              routes: [
                GoRoute(
                  path: 'card/:cardUid',
                  pageBuilder: (c, s) => _modal(
                    KanbanCardScreen(cardUid: s.pathParameters['cardUid']!),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (c, s) => _slide(const SettingsScreen()),
          routes: [
            GoRoute(
              path: 'gallery',
              pageBuilder: (c, s) => _slide(const DesignGalleryScreen()),
            ),
          ],
        ),
        GoRoute(
          path: '/eisenhower',
          pageBuilder: (c, s) => _fade(const EisenhowerScreen()),
          routes: [
            GoRoute(
              path: 'q/:id',
              pageBuilder: (c, s) => _fade(
                QuadrantScreen(
                  quadrant: Quadrant.of(
                    int.tryParse(s.pathParameters['id'] ?? '') ?? 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

CustomTransitionPage _fade(Widget child) => CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 200),
    );

CustomTransitionPage _slide(Widget child) => CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, animation, __, child) => SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(1, 0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 280),
    );

CustomTransitionPage _modal(Widget child) => CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, animation, __, child) => SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, 1), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 300),
    );
