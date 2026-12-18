import 'package:flutter/material.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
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

/// On phones, switches between the tabs like pages of one strip: the
/// new screen slides in from the side its tab is on, the old one slides
/// out the other way. The background stays put: tab screens are
/// transparent and the shell paints it (see MainShell).
///
/// A pure translation: unlike a fade, it needs no offscreen layer, whose
/// first frame cost 30–40 ms on the S22 on every switch.
CustomTransitionPage _tab(NavTab tab, Widget child) {
  _TabDirection.visit(tab);
  return CustomTransitionPage(
    key: ValueKey(tab),
    child: child,
    transitionDuration: _tabDuration,
    reverseTransitionDuration: _tabDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      if (wideLayout(context)) return _reveal(animation, child);
      final dir = _TabDirection.value.toDouble();
      final curve = CurveTween(curve: Curves.easeOutCubic);
      // Incoming: from the side of its tab. Outgoing (secondary, driven by
      // the screen that replaces it): away to the opposite side.
      return SlideTransition(
        position: animation.drive(
          Tween(begin: Offset(dir, 0), end: Offset.zero).chain(curve),
        ),
        child: SlideTransition(
          position: secondaryAnimation.drive(
            Tween(begin: Offset.zero, end: Offset(-dir, 0)).chain(curve),
          ),
          child: child,
        ),
      );
    },
  );
}

const _tabDuration = Duration(milliseconds: 280);

/// Which way the last tab switch went: +1 when the new tab is to the right
/// of the previous one, -1 when to the left.
abstract final class _TabDirection {
  static NavTab _last = NavTab.home;
  static int value = 1;

  /// Called whenever a tab page is built; only a change of tab counts
  /// (pages are also rebuilt for the same tab).
  static void visit(NavTab tab) {
    if (tab == _last) return;
    value = tab.index > _last.index ? 1 : -1;
    _last = tab;
  }
}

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

CustomTransitionPage _slide(Widget child,
        {LocalKey? key, bool modal = false}) =>
    CustomTransitionPage(
        key: key,
        child: child,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 160),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          if (wideLayout(context)) return _reveal(animation, child);
          return SlideTransition(
            position: animation.drive(
              Tween(
                      begin: modal ? const Offset(0, 1) : const Offset(1, 0),
                      end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: child,
          );
        });

CustomTransitionPage _modal(Widget child) => _slide(child, modal: true);
