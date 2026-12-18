import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/actions.dart';
import 'package:minder/data/lists_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/checklists/list_dialogs.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/action_panel.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/empty_state.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// «Списки» (Figma 37:1227, empty 247:2076).
class ChecklistsScreen extends ConsumerStatefulWidget {
  const ChecklistsScreen({super.key});

  @override
  ConsumerState<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends ConsumerState<ChecklistsScreen> {
  /// The list whose «⋮» panel is open.
  String? _panelFor;

  ListsRepository get _repo => ref.read(listsRepositoryProvider);

  Future<void> _editWindow(Checklist list, List<Checklist> all) async {
    final l10n = context.l10n;
    final result = await showWindowDialog(
      context,
      initial: list.hasWindow
          ? TimeWindow(list.windowStart!, list.windowEnd!)
          : null,
      validate: (window) {
        final other =
            findWindowConflict(all, listUid: list.uid, window: window);
        if (other == null) return null;
        return l10n.listWindowConflict(
          other.title,
          TimeWindow(other.windowStart!, other.windowEnd!).format(),
        );
      },
    );
    if (result == null) return;
    // The repository re-checks overlaps inside the transaction.
    await _repo.setWindow(list.uid, result.cleared ? null : result.window);
    setState(() => _panelFor = null);
  }

  Future<void> _rename(Checklist list) async {
    final l10n = context.l10n;
    final title = await showTextInputDialog(
      context,
      title: l10n.listRenameTitle,
      hint: l10n.dialogNewListHint,
      confirmLabel: l10n.commonChange,
      initialValue: list.title,
    );
    if (title == null) return;
    await _repo.rename(list.uid, title);
    setState(() => _panelFor = null);
  }

  Future<void> _delete(Checklist list) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.listDeleteMessage,
      confirmLabel: l10n.commonDelete,
    );
    if (!ok) return;
    await _repo.delete(list.uid);
    setState(() => _panelFor = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lists = ref.watch(checklistsProvider).valueOrNull;

    final Widget body;
    if (lists == null) {
      body = const SizedBox.shrink();
    } else if (lists.isEmpty) {
      body = EmptyState(
        icon: AppIcons.emptyLists,
        title: l10n.listsEmptyTitle,
        hint: l10n.listsEmptyHint,
        addTooltip: l10n.newElementList,
        onAdd: () => CreateFlows.list(context, ref),
      );
    } else {
      body = ListView.separated(
        padding: wideLayout(context)
            ? const EdgeInsets.fromLTRB(24, 8, 24, 24)
            : EdgeInsets.fromLTRB(
                16,
                10,
                16,
                MinderScaffold.navInset(context),
              ),
        itemCount: lists.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.rowGap),
        itemBuilder: (context, i) {
          final list = lists[i];
          if (wideLayout(context)) {
            return Material(
                color: AppColors.block,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                    onTap: () => context.push('/checklists/${list.uid}'),
                    leading: Icon(
                        list.hasWindow
                            ? Icons.schedule_rounded
                            : Icons.checklist_rounded,
                        size: 20,
                        color: AppColors.grey),
                    title:
                        Text(list.title, style: const TextStyle(fontSize: 16)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (list.hasWindow)
                        Text(
                            TimeWindow(list.windowStart!, list.windowEnd!)
                                .format(),
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.grey)),
                      PopupMenuButton<VoidCallback>(
                          onSelected: (action) => action(),
                          itemBuilder: (_) => [
                                PopupMenuItem(
                                    value: () => _editWindow(list, lists),
                                    child: Text(l10n.listActionTime)),
                                PopupMenuItem(
                                    value: () => _rename(list),
                                    child: Text(l10n.commonChange)),
                                PopupMenuItem(
                                    value: () => _delete(list),
                                    child: Text(l10n.commonDelete)),
                              ]),
                    ])));
          }
          return PanelSwitcher(
            key: ValueKey(list.uid),
            open: _panelFor == list.uid,
            panel: ActionPanel(
              onClose: () => setState(() => _panelFor = null),
              actions: [
                PanelAction(
                  icon: AppIcons.clock,
                  label: l10n.listActionTime,
                  onTap: () => _editWindow(list, lists),
                ),
                PanelAction(
                  icon: AppIcons.edit,
                  label: l10n.commonChange,
                  onTap: () => _rename(list),
                ),
                PanelAction(
                  icon: AppIcons.trash,
                  label: l10n.commonDelete,
                  onTap: () => _delete(list),
                ),
              ],
            ),
            row: _ListRow(
              list: list,
              onTap: () => context.push('/checklists/${list.uid}'),
              onMore: () => setState(() => _panelFor = list.uid),
            ),
          );
        },
      );
    }

    return MinderScaffold(
      // A tab screen: the shell paints the background.
      background: false,
      header: TopLevelHeader(
          title: l10n.listsTitle,
          desktopAction: lists?.isNotEmpty == true
              ? FilledButton.tonalIcon(
                  onPressed: () => CreateFlows.list(context, ref),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.newElementList,
                      style: const TextStyle(fontSize: 15)))
              : null),
      body: body,
    );
  }
}

/// A list on the «Списки» screen: clock icon for a timed list, a square for
/// a plain one, title, window and «⋮».
class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.list,
    required this.onTap,
    required this.onMore,
  });

  final Checklist list;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final window =
        list.hasWindow ? TimeWindow(list.windowStart!, list.windowEnd!) : null;
    return MinderBlock(
      radius: AppRadius.card,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Row(
          children: [
            const SizedBox(width: 16),
            AppIcon(
              window != null ? AppIcons.listTimed : AppIcons.listPlain,
              size: 22,
              color: window != null ? AppColors.primary : AppColors.grey,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                          text: list.title,
                          style: context.text.body.copyWith(fontSize: 17)),
                      if (window != null) ...[
                        const TextSpan(text: '  '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Text(
                            window.format(),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            KebabButton(onPressed: onMore, tooltip: context.l10n.commonMore),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
