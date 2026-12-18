import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/actions.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/kanban/kanban_ui.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/empty_state.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// Boards (Figma 47:1626, empty 247:2196): a two-column grid of tiles whose
/// strip and label show the board's state.
class KanbanScreen extends ConsumerWidget {
  const KanbanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boards = ref.watch(boardsProvider).valueOrNull;
    final cards = ref.watch(allCardsProvider).valueOrNull ?? const [];
    final now = ref.watch(clockProvider).valueOrNull ?? DateTime.now();

    final Widget body;
    if (boards == null) {
      body = const SizedBox.shrink();
    } else if (boards.isEmpty) {
      body = EmptyState(
        icon: AppIcons.emptyKanban,
        title: l10n.kanbanEmptyTitle,
        hint: l10n.kanbanEmptyHint,
        addTooltip: l10n.newElementBoard,
        onAdd: () => CreateFlows.board(context, ref),
      );
    } else {
      body = GridView.builder(
        padding: wideLayout(context)
            ? const EdgeInsets.fromLTRB(24, 8, 24, 24)
            : EdgeInsets.fromLTRB(
                AppSpacing.screenEdge,
                AppSpacing.blockGap,
                AppSpacing.screenEdge,
                MinderScaffold.navInset(context),
              ),
        gridDelegate: wideLayout(context)
            ? const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 330,
                mainAxisExtent: 118,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16)
            : const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.blockGap,
                mainAxisSpacing: AppSpacing.blockGap,
                childAspectRatio: 189 / 162,
              ),
        itemCount: boards.length,
        itemBuilder: (context, i) {
          final board = boards[i];
          return _BoardTile(
            board: board,
            label: boardLabel(cards.where((c) => c.boardUid == board.uid), now),
            onTap: () => context.push('/kanban/${board.uid}'),
          );
        },
      );
    }

    return MinderScaffold(
      // A tab screen: the shell paints the background.
      background: false,
      header: TopLevelHeader(
          title: l10n.kanbanTitle,
          desktopAction: boards?.isNotEmpty == true
              ? FilledButton.tonalIcon(
                  onPressed: () => CreateFlows.board(context, ref),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.newElementBoard,
                      style: const TextStyle(fontSize: 15)))
              : null),
      body: body,
    );
  }
}

class _BoardTile extends StatelessWidget {
  const _BoardTile({
    required this.board,
    required this.label,
    required this.onTap,
  });

  final KanbanBoard board;
  final BoardLabel label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = label.color;
    if (wideLayout(context)) {
      return Material(
          color: AppColors.block,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: onTap,
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                            child: Text(board.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600))),
                        Row(children: [
                          Icon(Icons.circle, size: 9, color: color),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(label.label(context.l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 14, color: AppColors.grey))),
                          const Icon(Icons.chevron_right_rounded,
                              size: 18, color: AppColors.grey),
                        ]),
                      ]))));
    }
    return MinderBlock(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 9, color: color),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 14, 0),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: board.title),
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: AppIcon(
                          AppIcons.chevronRight,
                          size: 12,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleObject,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 0, 21, 18),
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.label(context.l10n),
                  style: context.text.body.copyWith(color: AppColors.block),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
