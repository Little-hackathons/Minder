import 'package:flutter/services.dart';
import 'package:minder/features/inbox.dart';
import 'package:minder/data/providers.dart';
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
    final labels = context.l10n;
    Widget destination(String path, String title, Widget icon) {
      final selected = location == path ||
          (path != '/home' && location.startsWith('$path/'));
      return Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: ListTile(
          selected: selected,
          selectedColor: AppColors.primary,
          selectedTileColor: AppColors.darkened,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: icon,
          title: Text(title, style: const TextStyle(fontSize: 15)),
          onTap: () {
            if (path == '/settings') {
              if (!selected) context.push(path);
            } else {
              context.go(path);
            }
          },
        ),
      );
    }

    return Material(
      color: AppColors.block,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
        children: [
          Row(children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset('assets/images/minder_logo.png', width: 36)),
            const SizedBox(width: 12),
            Text(labels.appTitle, style: context.text.titleScreen),
          ]),
          const SizedBox(height: 32),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: Text(labels.navCreate),
          ),
          const SizedBox(height: 22),
          destination('/inbox', '${labels.inbox}  $count',
              const Icon(Icons.inbox_outlined, size: 21)),
          destination('/today', labels.noteToday,
              const Icon(Icons.today_outlined, size: 21)),
          destination('/scheduled', labels.plannedNotes,
              const Icon(Icons.event_outlined, size: 21)),
          for (final tab in NavTab.values)
            destination(
                tab.path,
                tab.label(labels),
                AppIcon(tab.icon,
                    size: 22,
                    color: NavTab.fromLocation(location) == tab &&
                            location != '/home/nine'
                        ? AppColors.primary
                        : AppColors.grey)),
          destination('/home/nine', labels.homeNine,
              const Icon(Icons.grid_view_rounded, size: 21)),
          const Divider(height: 36),
          destination('/archive', labels.ideasArchive,
              const Icon(Icons.inventory_2_outlined, size: 21)),
          destination('/trash', labels.noteTrash,
              const Icon(Icons.delete_outline, size: 21)),
          ListTile(
              onTap: onTools,
              leading: const Icon(Icons.add_box_outlined),
              title: Text(labels.newElementTitle)),
          destination('/settings', labels.settingsTitle,
              const Icon(Icons.settings_outlined, size: 21)),
        ],
      ),
    );
  }
}
