import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/kanban_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/kanban/kanban_ui.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// A board (Figma 177:157): three fixed columns that page horizontally with
/// the next one peeking in. Cards are dragged after a long press, between
/// and inside columns, with auto-scroll near the edges.
class KanbanBoardScreen extends ConsumerStatefulWidget {
  const KanbanBoardScreen({super.key, required this.boardUid});

  final String boardUid;

  /// Column width and gap from the design.
  static const columnWidth = 297.0;
  static const columnGap = 27.0;

  @override
  ConsumerState<KanbanBoardScreen> createState() => _KanbanBoardScreenState();
}

class _KanbanBoardScreenState extends ConsumerState<KanbanBoardScreen> {
  PageController? _pages;
  double? _pagesWidth;

  final _lists = {
    for (final s in CardStatus.values) s: ScrollController(),
  };
  final _listKeys = {for (final s in CardStatus.values) s: GlobalKey()};
  final _cardKeys = <String, GlobalKey>{};

  // Drag state.
  String? _dragging;
  Offset? _pointer;
  CardStatus? _hoverStatus;
  int? _hoverIndex;
  Timer? _autoScroll;
  DateTime _lastPageTurn = DateTime(0);

  KanbanRepository get _repo => ref.read(kanbanRepositoryProvider);

  @override
  void dispose() {
    _autoScroll?.cancel();
    _pages?.dispose();
    for (final c in _lists.values) {
      c.dispose();
    }
    super.dispose();
  }

  PageController _pagesFor(double width) {
    if (_pages == null || _pagesWidth != width) {
      final page = _pages?.hasClients == true ? _pages!.page?.round() ?? 0 : 0;
      _pages?.dispose();
      _pagesWidth = width;
      _pages = PageController(
        initialPage: page,
        viewportFraction:
            ((KanbanBoardScreen.columnWidth + KanbanBoardScreen.columnGap) /
                    width)
                .clamp(0.1, 1.0),
      );
    }
    return _pages!;
  }

  GlobalKey _keyFor(String uid) => _cardKeys.putIfAbsent(uid, GlobalKey.new);

  // ─── Drag ─────────────────────────────────────────────────────────────────

  void _startDrag(String uid) {
    HapticFeedback.mediumImpact();
    setState(() => _dragging = uid);
    _autoScroll = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _tickAutoScroll(),
    );
  }

  void _endDrag() {
    _autoScroll?.cancel();
    _autoScroll = null;
    setState(() {
      _dragging = null;
      _pointer = null;
      _hoverStatus = null;
      _hoverIndex = null;
    });
  }

  /// Where the dragged card would land in [status]: the number of other
  /// cards whose middle is above the finger.
  void _updateHover(CardStatus status, List<KanbanCard> cards) {
    final pointer = _pointer;
    if (pointer == null) return;
    var index = 0;
    for (final card in cards) {
      if (card.uid == _dragging) continue;
      final box =
          _cardKeys[card.uid]?.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final middle = box.localToGlobal(Offset(0, box.size.height / 2)).dy;
      if (middle < pointer.dy) index++;
    }
    if (status != _hoverStatus || index != _hoverIndex) {
      setState(() {
        _hoverStatus = status;
        _hoverIndex = index;
      });
    }
  }

  Future<void> _drop(CardStatus status) async {
    final uid = _dragging;
    final index = _hoverIndex ?? 0;
    _endDrag();
    if (uid != null) await _repo.moveCard(uid, status, index);
  }

  /// Near the screen sides: turn to the next column. Near the top or bottom
  /// of a column: scroll it.
  void _tickAutoScroll() {
    final pointer = _pointer;
    final pages = _pages;
    if (pointer == null || pages == null || !pages.hasClients) return;

    const edge = 40.0;
    final width = MediaQuery.sizeOf(context).width;
    final now = DateTime.now();
    if (now.difference(_lastPageTurn) > const Duration(milliseconds: 700)) {
      final page = pages.page?.round() ?? 0;
      int? target;
      if (pointer.dx > width - edge && page < CardStatus.values.length - 1) {
        target = page + 1;
      } else if (pointer.dx < edge && page > 0) {
        target = page - 1;
      }
      if (target != null) {
        _lastPageTurn = now;
        pages.animateToPage(
          target,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    }

    final status = _hoverStatus;
    if (status == null) return;
    final list = _lists[status]!;
    final box =
        _listKeys[status]!.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !list.hasClients) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    const zone = 70.0;
    double delta = 0;
    if (pointer.dy < top + zone) {
      delta = -12 * (1 - (pointer.dy - top).clamp(0, zone) / zone);
    } else if (pointer.dy > bottom - zone) {
      delta = 12 * (1 - (bottom - pointer.dy).clamp(0, zone) / zone);
    }
    if (delta != 0) {
      final position = list.position;
      list.jumpTo(
        (position.pixels + delta)
            .clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    }
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  Future<void> _addCard() async {
    final uid = await _repo.addCard(widget.boardUid);
    if (mounted) context.push('/kanban/${widget.boardUid}/card/$uid');
  }

  Future<void> _deleteBoard() async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.kanbanDeleteBoardMessage,
      confirmLabel: l10n.commonDelete,
    );
    if (!ok) return;
    await _repo.deleteBoard(widget.boardUid);
    if (mounted) context.go('/kanban');
  }

  // ─── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final board = ref
        .watch(boardsProvider)
        .valueOrNull
        ?.where((b) => b.uid == widget.boardUid)
        .firstOrNull;
    final cards =
        ref.watch(boardCardsProvider(widget.boardUid)).valueOrNull ?? const [];
    final now = ref.watch(clockProvider).valueOrNull ?? DateTime.now();

    return MinderScaffold(
      header: DetailHeader(
        title: board?.title ?? '',
        trailing: IconButton(
          tooltip: l10n.kanbanDeleteBoard,
          onPressed: _deleteBoard,
          icon:
              const AppIcon(AppIcons.trash, height: 30, color: AppColors.grey),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 810
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final status in CardStatus.values)
                        Expanded(
                            child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: _column(
                              context,
                              status,
                              cards
                                  .where((card) => card.status == status)
                                  .toList(),
                              now),
                        )),
                    ]),
              )
            : PageView(
                controller: _pagesFor(box.maxWidth),
                padEnds: false,
                children: [
                  for (final status in CardStatus.values)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: KanbanBoardScreen.columnGap,
                      ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: KanbanBoardScreen.columnWidth,
                          child: _column(
                            context,
                            status,
                            cards.where((c) => c.status == status).toList(),
                            now,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _column(
    BuildContext context,
    CardStatus status,
    List<KanbanCard> cards,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final hovering = _dragging != null && _hoverStatus == status;
    final first = status == CardStatus.values.first;

    final items = <Widget>[];
    var shown = 0;
    for (final card in cards) {
      final isDragged = card.uid == _dragging;
      if (!isDragged && hovering && _hoverIndex == shown) {
        items.add(const _DropLine());
      }
      items.add(
        Padding(
          key: ValueKey(card.uid),
          padding: const EdgeInsets.only(bottom: AppSpacing.rowGap),
          child: _DraggableCard(
            key: _keyFor(card.uid),
            card: card,
            now: now,
            onTap: () =>
                context.push('/kanban/${widget.boardUid}/card/${card.uid}'),
            onDragStarted: () => _startDrag(card.uid),
            onDragUpdate: (global) {
              _pointer = global;
              final s = _hoverStatus;
              if (s != null) {
                _updateHover(
                  s,
                  ref
                          .read(boardCardsProvider(widget.boardUid))
                          .valueOrNull
                          ?.where((c) => c.status == s)
                          .toList() ??
                      const [],
                );
              }
            },
            onDragEnd: _endDrag,
          ),
        ),
      );
      if (!isDragged) shown++;
    }
    if (hovering && (_hoverIndex ?? 0) >= shown) items.add(const _DropLine());

    if (first) {
      items.add(
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Center(
            child: _AddCardButton(
              tooltip: l10n.kanbanAddCard,
              onPressed: _addCard,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.blockGap),
        MinderBlock(
          radius: AppRadius.card,
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                const SizedBox(width: 25),
                Expanded(
                  child: Text(
                    status.label(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSection,
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 36),
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: AppColors.darkened,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${cards.length}',
                    style: context.text.number.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        Expanded(
          child: DragTarget<String>(
            onWillAcceptWithDetails: (_) => true,
            onMove: (_) => _updateHover(status, cards),
            onAcceptWithDetails: (_) => _drop(status),
            builder: (context, _, __) => ListView(
              key: _listKeys[status],
              controller: _lists[status],
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewPaddingOf(context).bottom + 24,
              ),
              children: items,
            ),
          ),
        ),
      ],
    );
  }
}

/// A card that can be dragged after a long press.
class _DraggableCard extends StatelessWidget {
  const _DraggableCard({
    super.key,
    required this.card,
    required this.now,
    required this.onTap,
    required this.onDragStarted,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final KanbanCard card;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onDragStarted;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;

  /// Long enough that a scroll or a tap never picks a card up by accident.
  static const pickUpDelay = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) {
    final tile = KanbanCardTile(card: card, now: now, onTap: onTap);
    return LongPressDraggable<String>(
      data: card.uid,
      delay: pickUpDelay,
      hapticFeedbackOnStart: false,
      onDragStarted: onDragStarted,
      onDragUpdate: (d) => onDragUpdate(d.globalPosition),
      onDragEnd: (_) => onDragEnd(),
      onDraggableCanceled: (_, __) => onDragEnd(),
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: KanbanBoardScreen.columnWidth,
          child: Transform.rotate(
            angle: 0.02,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.card),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x73000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: KanbanCardTile(card: card, now: now),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: tile),
      child: tile,
    );
  }
}

/// Where the dragged card will land.
class _DropLine extends StatelessWidget {
  const _DropLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      margin: const EdgeInsets.only(bottom: AppSpacing.rowGap),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// «+» under the first column (Figma 177:295).
class _AddCardButton extends StatelessWidget {
  const _AddCardButton({required this.onPressed, required this.tooltip});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadows.button,
        ),
        child: Material(
          color: AppColors.darkened,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: const SizedBox(
              width: 162,
              height: 54,
              child: Center(
                child: AppIcon(
                  AppIcons.plus,
                  size: 26,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
