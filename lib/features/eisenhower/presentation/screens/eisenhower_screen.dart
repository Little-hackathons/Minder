import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// Eisenhower matrix (Figma 47:1860, empty 247:2293): four quadrant cards
/// filling the screen, no scrolling.
class EisenhowerScreen extends ConsumerWidget {
  const EisenhowerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(matrixTasksProvider).valueOrNull ?? const [];
    final inWork = ref.watch(inWorkTaskUidsProvider);
    final bottom = MediaQuery.viewPaddingOf(context).bottom +
        16 +
        AppSpacing.bottomNavHeight +
        AppSpacing.blockGap;

    Widget card(Quadrant q) {
      final active = tasks.where((t) => t.quadrant == q.id && !t.isCompleted);
      return _QuadrantCard(
        quadrant: q,
        active: active.length,
        inWork: active.where((t) => inWork.contains(t.uid)).length,
        onTap: () => context.push('/eisenhower/q/${q.id}'),
      );
    }

    if (wideLayout(context)) {
      final l = context.l10n;
      Widget cell(Quadrant q) {
        final items =
            tasks.where((t) => t.quadrant == q.id && !t.isCompleted).toList();
        final working = items.where((t) => inWork.contains(t.uid)).length;
        return Expanded(
            child: Material(
                color: AppColors.block,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                    onTap: () => context.push('/eisenhower/q/${q.id}'),
                    child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                MiniMatrixIcon(highlight: q, size: 19),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(q.title(l),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 17))),
                                const Icon(Icons.chevron_right_rounded,
                                    size: 18, color: AppColors.grey),
                              ]),
                              const SizedBox(height: 10),
                              Text(q.advice(l),
                                  style: const TextStyle(
                                      fontSize: 15, color: AppColors.grey)),
                              const SizedBox(height: 22),
                              for (final t in items.take(3))
                                Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Text(t.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 15))),
                              const Spacer(),
                              if (items.isNotEmpty)
                                Text(l.matrixInWork(working, items.length),
                                    style: const TextStyle(
                                        fontSize: 13, color: AppColors.grey)),
                            ])))));
      }

      return MinderScaffold(
          background: false,
          header: TopLevelHeader(title: l.matrixTitle),
          body: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              children: [
                for (final pair in [
                  [Quadrant.importantUrgent, Quadrant.importantNotUrgent],
                  [Quadrant.notImportantUrgent, Quadrant.notImportantNotUrgent]
                ]) ...[
                  IntrinsicHeight(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                        cell(pair.first),
                        const SizedBox(width: 16),
                        cell(pair.last)
                      ])),
                  const SizedBox(height: 16),
                ],
                Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.tonalIcon(
                        onPressed: () =>
                            MatrixFlows.createFromFab(context, ref),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l.newElementMatrixTask))),
              ]));
    }

    return MinderScaffold(
      // A tab screen: the shell paints the background.
      background: false,
      header: TopLevelHeader(title: context.l10n.matrixTitle),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          AppSpacing.blockGap,
          AppSpacing.screenEdge,
          bottom,
        ),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: card(Quadrant.importantUrgent)),
                  const SizedBox(width: AppSpacing.blockGap),
                  Expanded(child: card(Quadrant.importantNotUrgent)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: card(Quadrant.notImportantUrgent)),
                  const SizedBox(width: AppSpacing.blockGap),
                  Expanded(child: card(Quadrant.notImportantNotUrgent)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A quadrant card: outlined in its urgency colour, «Важно / Срочно» with
/// the chevron, the advice in big coloured letters and the «x/y в работе»
/// badge in the corner. The whole card is tappable.
class _QuadrantCard extends StatelessWidget {
  const _QuadrantCard({
    required this.quadrant,
    required this.active,
    required this.inWork,
    required this.onTap,
  });

  final Quadrant quadrant;
  final int active;
  final int inWork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = quadrant.color;
    return Material(
      color: AppColors.block,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.block),
        side: BorderSide(color: color, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 29, 25, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: Text(
                        quadrant.shortTitle(l10n),
                        style: context.text.titleSection,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 18, left: 6),
                    child: AppIcon(
                      AppIcons.chevronRight,
                      size: 12,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            // The advice wraps by width like in the design («Добавь в /
            // планы») and shrinks only if the card is too low for it.
            Expanded(
              // Full card width, as the text box in the design.
              child: Padding(
                padding: EdgeInsets.zero,
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: box.maxWidth,
                        child: Text(
                          quadrant.advice(l10n),
                          textAlign: TextAlign.center,
                          style: context.text.display.copyWith(color: color),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                height: 30,
                padding: const EdgeInsets.only(left: 16, right: 18),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(15),
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    active == 0
                        ? l10n.matrixNotFilled
                        : l10n.matrixInWork(inWork, active),
                    maxLines: 1,
                    style: context.text.body.copyWith(color: AppColors.block),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
