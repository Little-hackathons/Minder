import 'package:flutter/material.dart';
import 'package:minder/features/inbox.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/features/home/home_screen.dart';
import 'package:minder/features/nine/nine_screen.dart';
import 'package:minder/features/settings/settings_screen.dart';
import 'package:minder/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:minder/features/checklists/presentation/screens/checklist_detail_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_board_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_card_screen.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/features/eisenhower/presentation/screens/eisenhower_screen.dart';
import 'package:minder/features/eisenhower/presentation/screens/quadrant_screen.dart';
import 'package:minder/shared/widgets/bottom_nav.dart';
import 'package:minder/shared/widgets/main_shell.dart';

final router = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        for (final folder in Folder.values)
          GoRoute(
              path: '/${folder.name}',
              pageBuilder: (context, state) => _slide(
                  InboxScreen(key: ValueKey(folder), folder: folder),
                  key: state.pageKey)),
        GoRoute(
          path: '/home',
          pageBuilder: (c, s) => _tab(NavTab.home, const HomeScreen()),
          routes: [
            GoRoute(
              path: 'nine',
              pageBuilder: (c, s) => _slide(const NineScreen()),
            ),
          ],
        ),
        GoRoute(
          path: '/checklists',
          pageBuilder: (c, s) => _tab(NavTab.lists, const ChecklistsScreen()),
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
          pageBuilder: (c, s) => _tab(NavTab.kanban, const KanbanScreen()),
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
        ),
        GoRoute(
          path: '/eisenhower',
          pageBuilder: (c, s) => _tab(NavTab.matrix, const EisenhowerScreen()),
          routes: [
            GoRoute(
              path: 'q/:id',
              pageBuilder: (c, s) => _slide(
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

/// During a replacement Flutter retains the old route until the incoming
/// route is opaque. Keep its state, but paint only the selected screen.
Widget _screenTransition(BuildContext context, Animation<double> animation,
    Animation<double> secondary, Widget child) {
  final visible = ModalRoute.isCurrentOf(context) ?? true;
  return Offstage(
      offstage: !visible,
      child: MediaQuery.disableAnimationsOf(context)
          ? child
          : _reveal(animation, child));
}

CustomTransitionPage _tab(NavTab tab, Widget child) => CustomTransitionPage(
      key: ValueKey(tab),
      child: child,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: _screenTransition,
    );

Widget _reveal(Animation<double> animation, Widget child) {
  final eased = animation.drive(CurveTween(curve: Curves.easeOutCubic));
  return FadeTransition(
    opacity: eased,
    child: SlideTransition(
      position:
          eased.drive(Tween(begin: const Offset(0, .012), end: Offset.zero)),
      child: child,
    ),
  );
}

CustomTransitionPage _slide(
  Widget child, {
  LocalKey? key,
}) =>
    CustomTransitionPage(
        key: key,
        child: child,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 160),
        transitionsBuilder: _screenTransition);

CustomTransitionPage _modal(Widget child) => _slide(child);
