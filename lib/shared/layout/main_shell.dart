import 'package:flutter/services.dart';
import 'package:minder/features/inbox/inbox_screen.dart';
import 'package:minder/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/data/create_flows.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/ui/app_icon.dart';
import 'package:minder/shared/layout/bottom_nav.dart';
import 'package:minder/shared/layout/minder_scaffold.dart';
import 'package:minder/shared/ui/minder_sheet.dart';

/// Wraps every route: the current screen plus the floating bottom
/// navigation on top-level screens.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const channel = MethodChannel('minder/capture');
  bool capturing = false;

  @override
  void initState() {
    super.initState();
    channel.setMethodCallHandler((call) async {
      if (call.method == 'capture' && mounted) await capture();
    });
  }

  Future<void> capture() async {
    if (capturing) return;
    capturing = true;
    try {
      await quickCapture(context, ref);
    } finally {
      capturing = false;
    }
  }

  @override
  void dispose() {
    channel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final tab = NavTab.fromLocation(location);
    // The bar is shown on the four top-level screens and, as in the design,
    // on a matrix quadrant and on «Девять дел».
    final showNav = tab != null &&
        (location == tab.path ||
            location.startsWith('/eisenhower/q/') ||
            location == '/home/nine');
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    final wide = wideLayout(context);
    return CallbackShortcuts(
        bindings: {
          if (wide)
            const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
                capture(),
        },
        child: Stack(
          children: [
            // One fixed background for the transparent tab screens, which
            // slide over it (other screens paint their own).
            const Positioned.fill(child: MinderBackground()),
            // Own layer for the screen: a ripple or a state change in the bar
            // doesn't repaint the screen, and the screen's own repaints don't
            // repaint the bar's widgets.
            Positioned.fill(
              left: wide ? 216 : 0,
              child: Center(
                  child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxWidth: wide ? 1220 : double.infinity),
                child: RepaintBoundary(child: widget.child),
              )),
            ),
            if (wide)
              Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 216,
                  child: _Sidebar(
                      location: location,
                      onCreate: capture,
                      onTools: () => showNewElementSheet(context, ref),
                      count: ref
                              .watch(entriesProvider)
                              .valueOrNull
                              ?.where(pending)
                              .length ??
                          0)),

            if (showNav && !wide)
              Positioned(
                // Same side margin as every other block on the screen.
                left: 14 + MediaQuery.viewPaddingOf(context).left,
                right: 14 + MediaQuery.viewPaddingOf(context).right,
                bottom: bottom + 10,
                child: MinderBottomNav(
                  current: tab,
                  onSelect: (tab) => context.go(tab.path),
                  onFab: () => showNewElementSheet(context, ref),
                  fabTooltip: context.l10n.navCreate,
                ),
              ),
          ],
        ));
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
          icon: const Icon(Icons.edit_note),
          label: context.l10n.quickNote,
          onTap: () => then(() => quickCapture(context, ref))),
      SheetOption(
          icon: const Icon(Icons.inbox_outlined),
          label: context.l10n.inbox,
          onTap: () {
            popSheet<void>(context);
            context.push('/inbox');
          }),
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

class _Sidebar extends StatelessWidget {
  const _Sidebar(
      {required this.location,
      required this.onCreate,
      required this.onTools,
      required this.count});
  final VoidCallback onTools;
  final int count;
  final String location;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final duration = motionTime(context, 160);
    Widget destination(String path, String title, IconData icon) {
      final selected = location == path ||
          (path != '/home' && location.startsWith('$path/'));
      final color = selected ? AppColors.primary : AppColors.white;
      return Semantics(
        selected: selected,
        child: AnimatedContainer(
          key: ValueKey(path),
          duration: duration,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(vertical: 1),
          decoration: BoxDecoration(
              color: selected ? AppColors.darkened : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.button)),
          child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.button),
                onTap: () {
                  if (path == '/settings') {
                    if (!selected) context.push(path);
                  } else {
                    context.go(path);
                  }
                },
                child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(children: [
                      Icon(icon,
                          size: 19, color: selected ? color : AppColors.grey),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: color,
                                  fontWeight: FontWeight.w500))),
                      if (path == '/inbox')
                        AnimatedSwitcher(
                            duration: duration,
                            child: count == 0
                                ? null
                                : Text('$count',
                                    key: ValueKey(count),
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: selected
                                            ? color
                                            : AppColors.grey))),
                    ])),
              )),
        ),
      );
    }

    return Material(
        color: AppColors.block,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(children: [
                          Padding(
                              padding: const EdgeInsets.fromLTRB(10, 24, 0, 22),
                              child: Row(children: [
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                        'assets/images/minder_logo.png',
                                        width: 31)),
                                const SizedBox(width: 11),
                                Text(l.appTitle,
                                    style: context.text.titleScreen.copyWith(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w600)),
                              ])),
                          Row(children: [
                            Expanded(
                                child: Tooltip(
                                    message: '${l.quickNote}  ·  Ctrl+N',
                                    child: FilledButton(
                                        style: FilledButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(AppRadius.button))),
                                        onPressed: onCreate,
                                        child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.add_rounded,
                                                  size: 19),
                                              const SizedBox(width: 6),
                                              Text(l.navCreate,
                                                  style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600)),
                                            ])))),
                            const SizedBox(width: 6),
                            IconButton.filledTonal(
                                onPressed: onTools,
                                tooltip: l.newElementTitle,
                                style: IconButton.styleFrom(
                                    backgroundColor: AppColors.darkened,
                                    foregroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.button))),
                                icon: const Icon(Icons.expand_more_rounded)),
                          ]),
                          const SizedBox(height: 18),
                          destination('/home', l.navHome, Icons.home_outlined),
                          destination('/inbox', l.inbox, Icons.inbox_outlined),
                          destination(
                              '/today', l.noteToday, Icons.today_outlined),
                          destination('/scheduled', l.plannedNotes,
                              Icons.date_range_outlined),
                          const Divider(
                              height: 30,
                              indent: 10,
                              endIndent: 10,
                              color: Colors.white10),
                          destination(
                              '/home/nine', l.homeNine, Icons.apps_rounded),
                          destination('/checklists', l.navLists,
                              Icons.checklist_rounded),
                          destination('/kanban', l.navKanban,
                              Icons.view_kanban_outlined),
                          destination('/eisenhower', l.navMatrix,
                              Icons.grid_view_rounded),
                        ]),
                        Column(children: [
                          const SizedBox(height: 24),
                          destination('/archive', l.ideasArchive,
                              Icons.inventory_2_outlined),
                          destination('/trash', l.noteTrash,
                              Icons.delete_outline_rounded),
                          destination('/settings', l.settingsTitle,
                              Icons.settings_outlined),
                          const SizedBox(height: 14),
                        ]),
                      ]))),
        ));
  }
}
