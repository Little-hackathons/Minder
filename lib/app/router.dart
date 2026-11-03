import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasion/features/today/today_screen.dart';
import 'package:vasion/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:vasion/features/checklists/presentation/screens/checklist_detail_screen.dart';
import 'package:vasion/features/kanban/presentation/screens/kanban_screen.dart';
import 'package:vasion/features/kanban/presentation/screens/kanban_board_screen.dart';
import 'package:vasion/features/kanban/presentation/screens/kanban_card_screen.dart';
import 'package:vasion/features/eisenhower/presentation/screens/eisenhower_screen.dart';
import 'package:vasion/shared/widgets/main_shell.dart';

final router = GoRouter(
  initialLocation: '/today',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/today',
          pageBuilder: (c, s) => _fade(const TodayScreen()),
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
          path: '/eisenhower',
          pageBuilder: (c, s) => _fade(const EisenhowerScreen()),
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