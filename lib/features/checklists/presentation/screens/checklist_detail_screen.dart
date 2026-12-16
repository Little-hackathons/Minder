import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minder/core/logic/durations.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/lists_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/checklists/list_dialogs.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/progress_block.dart';
import 'package:minder/shared/widgets/screen_header.dart';
import 'package:minder/shared/widgets/task_row.dart';

/// A list with its items (Figma 134:421).
class ChecklistDetailScreen extends ConsumerStatefulWidget {
  const ChecklistDetailScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<ChecklistDetailScreen> createState() =>
      _ChecklistDetailScreenState();
}

class _ChecklistDetailScreenState extends ConsumerState<ChecklistDetailScreen> {
  final _newItem = TextEditingController();
  final _newItemFocus = FocusNode();

  /// Duration chosen with the clock button for the next new item.
  int? _pendingDuration;

  /// Order of the open items right after a drag, shown until the database
  /// reports the same order (avoids a jump back while it saves).
  List<String>? _optimisticOrder;

  ListsRepository get _repo => ref.read(listsRepositoryProvider);

  @override
  void dispose() {
    _newItem.dispose();
    _newItemFocus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final title = _newItem.text.trim();
    if (title.isEmpty) return;
    final duration = _pendingDuration;
    _newItem.clear();
    setState(() => _pendingDuration = null);
    await _repo.addItem(widget.uid, title, durationSeconds: duration);
    _newItemFocus.requestFocus();
  }

  Future<void> _pickPendingTime() async {
    final seconds =
        await showItemTimeDialog(context, initial: _pendingDuration);
    if (seconds == null) return;
    setState(() => _pendingDuration = seconds == 0 ? null : seconds);
  }

  Future<void> _edit(ChecklistItem item) async {
    final result = await showItemEditDialog(
      context,
      title: item.title,
      durationSeconds: item.durationSeconds,
    );
    switch (result) {
      case ItemEdited(:final title, :final durationSeconds):
        await _repo.updateItem(
          item.uid,
          title: title,
          durationSeconds: durationSeconds,
        );
      case ItemDeleted():
        await _repo.deleteItem(item.uid);
      case null:
        break;
    }
  }

  Future<void> _clearDone() async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.listClearDoneTitle,
      message: l10n.listClearDoneMessage,
      confirmLabel: l10n.listClearDoneConfirm,
    );
    if (ok) await _repo.clearDone(widget.uid);
  }

  void _reorder(List<ChecklistItem> open, int oldIndex, int newIndex) {
    final order = open.map((i) => i.uid).toList();
    if (newIndex > oldIndex) newIndex -= 1;
    order.insert(newIndex, order.removeAt(oldIndex));
    setState(() => _optimisticOrder = order);
    _repo.reorderOpenItems(widget.uid, order);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = ref
        .watch(checklistsProvider)
        .valueOrNull
        ?.where((l) => l.uid == widget.uid)
        .firstOrNull;
    final items =
        ref.watch(checklistItemsProvider(widget.uid)).valueOrNull ?? const [];

    var open = items.where((i) => !i.isCompleted).toList();
    final done = items.where((i) => i.isCompleted).toList();
    final optimistic = _optimisticOrder;
    if (optimistic != null) {
      final saved = open.map((i) => i.uid).toList();
      if (_sameOrder(saved, optimistic)) {
        _optimisticOrder = null;
      } else {
        final rank = {
          for (var i = 0; i < optimistic.length; i++) optimistic[i]: i
        };
        open = [...open]..sort(
            (a, b) =>
                (rank[a.uid] ?? 1 << 30).compareTo(rank[b.uid] ?? 1 << 30),
          );
      }
    }

    final remaining = remainingSeconds<ChecklistItem>(
      items,
      isDone: (i) => i.isCompleted,
      duration: (i) => i.durationSeconds,
    );

    const gap = SliverToBoxAdapter(
      child: SizedBox(height: AppSpacing.blockGap),
    );

    return MinderScaffold(
      resizeForKeyboard: true,
      header: DetailHeader(
        title: list?.title ?? '',
        trailing: done.isEmpty
            ? null
            : TextButton(
                onPressed: _clearDone,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.grey,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(
                  l10n.listClearDone,
                  textAlign: TextAlign.right,
                  style: context.text.labelTag.copyWith(color: AppColors.grey),
                ),
              ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenEdge,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                gap,
                if (items.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: ProgressBlock(
                      headline: l10n.listRemaining(l10n.duration(remaining)),
                      countLabel: l10n.listProgress(done.length, items.length),
                      done: done.length,
                      total: items.length,
                    ),
                  ),
                  gap,
                ],
                SliverToBoxAdapter(child: _newItemRow(context)),
                gap,
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: Text(
                      l10n.listEmptyItems,
                      textAlign: TextAlign.center,
                      style: context.text.body.copyWith(color: AppColors.grey),
                    ),
                  ),
                SliverReorderableList(
                  itemCount: open.length,
                  onReorderStart: (_) => HapticFeedback.mediumImpact(),
                  onReorder: (a, b) => _reorder(open, a, b),
                  proxyDecorator: _liftedRow,
                  itemBuilder: (context, i) {
                    final item = open[i];
                    // Drag by the handle right away, or by a long press
                    // anywhere on the row.
                    return ReorderableDelayedDragStartListener(
                      key: ValueKey(item.uid),
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.rowGap,
                        ),
                        child: TaskRow(
                          title: item.title,
                          done: false,
                          duration: _durationLabel(item),
                          onToggle: (v) => _repo.setDone(item.uid, v),
                          onTap: () => _edit(item),
                          trailingPadding: 0,
                          trailing: ReorderableDragStartListener(
                            index: i,
                            // A full-height, finger-sized grip area.
                            child: Container(
                              width: 52,
                              height: 54,
                              color: Colors.transparent,
                              alignment: Alignment.center,
                              child: const DragHandleBars(),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (done.isNotEmpty) ...[
                  if (open.isNotEmpty)
                    const SliverToBoxAdapter(
                      child: SizedBox(
                        height: AppSpacing.blockGap - AppSpacing.rowGap,
                      ),
                    ),
                  SliverList.separated(
                    itemCount: done.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.rowGap),
                    itemBuilder: (context, i) {
                      final item = done[i];
                      return TaskRow(
                        key: ValueKey(item.uid),
                        title: item.title,
                        done: true,
                        duration: _durationLabel(item),
                        onToggle: (v) => _repo.setDone(item.uid, v),
                        onTap: () => _edit(item),
                      );
                    },
                  ),
                  gap,
                  SliverToBoxAdapter(
                    child: Center(
                      child: WideButton(
                        label: l10n.listReset,
                        onPressed: () => _repo.reset(widget.uid),
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.viewPaddingOf(context).bottom + 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _durationLabel(ChecklistItem item) => item.durationSeconds == null
      ? null
      : context.l10n.duration(item.durationSeconds!);

  /// «Новый пункт…» field, clock button and «+» (Figma 165:152 / 165:175 /
  /// 165:161).
  Widget _newItemRow(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.block,
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: AppShadows.block,
            ),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                MinderTextField(
                  controller: _newItem,
                  focusNode: _newItemFocus,
                  hint: l10n.listNewItemHint,
                  radius: AppRadius.card,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _add(),
                  contentPaddingRight: _pendingDuration == null ? 16 : 90,
                ),
                if (_pendingDuration != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: TimeLabel(l10n.duration(_pendingDuration!)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.rowGap),
        SquareIconButton(
          icon: AppIcons.clock,
          primary: false,
          iconSize: 33,
          tooltip: l10n.listItemTimeTitle,
          onPressed: _pickPendingTime,
        ),
        const SizedBox(width: AppSpacing.rowGap),
        SquareIconButton(
          icon: AppIcons.plus,
          tooltip: l10n.listAddItem,
          onPressed: _add,
        ),
      ],
    );
  }
}

/// The dragged row: lifts slightly with a soft shadow while it moves.
Widget _liftedRow(Widget child, int index, Animation<double> animation) {
  return AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = Curves.easeOut.transform(animation.value);
      return Transform.scale(
        scale: 1 + 0.03 * t,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45 * t),
                blurRadius: 18 * t,
                offset: Offset(0, 6 * t),
              ),
            ],
          ),
          child: Material(color: Colors.transparent, child: child),
        ),
      );
    },
  );
}

bool _sameOrder(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
