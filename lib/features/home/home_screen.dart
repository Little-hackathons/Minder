import 'package:minder/data/matrix_repository.dart';
import 'package:minder/features/nine/nine_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/actions.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/design_scale.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';
import 'package:minder/shared/widgets/sky_icon.dart';

/// Home dashboard (Figma 37:1130, empty 247:1931): nine things, the list
/// whose time window is now, the mini matrix and upcoming kanban deadlines.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider).valueOrNull ?? DateTime.now();
    final date = DateFormat('EEEE, d MMMM', context.localeName).format(now);
    // Only the aspects used here: MediaQuery.of would also rebuild the
    // dashboard on every frame of the keyboard animation (viewInsets).
    final width = MediaQuery.sizeOf(context).width;
    if (wideLayout(context)) {
      return MinderScaffold(
        background: false,
        header: TopLevelHeader(title: context.l10n.appTitle, subtitle: date),
        body: LayoutBuilder(builder: (context, box) {
          final height = (box.maxHeight - 295).clamp(480.0, 850.0);
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              SizedBox(
                  height: height,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Expanded(flex: 6, child: _DailyPlan()),
                      const SizedBox(width: 18),
                      Expanded(
                          flex: 5,
                          child: Column(children: [
                            Expanded(child: _ListsWidget(now: now)),
                            const SizedBox(height: 18),
                            const Expanded(child: _MatrixWidget()),
                          ])),
                    ],
                  )),
              const SizedBox(height: 18),
              SizedBox(height: 245, child: _KanbanWidget(now: now)),
            ],
          );
        }),
      );
    }
    final viewBottom = MediaQuery.viewPaddingOf(context).bottom;
    // 27 px in the 423 px frame (DesignScale makes the layout width 423 on
    // phones; wider tablets get proportionally larger gaps).
    final gap = AppSpacing.blockGap * width / DesignScale.designWidth;
    // The floating navigation sits 16 px above the system inset.
    final bottom = viewBottom + 16 + AppSpacing.bottomNavHeight + gap;

    // The dashboard never scrolls: «Девять дел» keeps its natural height and
    // the two rows below share the rest equally (216 / 216 in the design).
    return MinderScaffold(
      // A tab screen: the shell paints the background.
      background: false,
      header: TopLevelHeader(title: context.l10n.appTitle, subtitle: date),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          gap,
          AppSpacing.screenEdge,
          bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _NineWidget(),
            SizedBox(height: gap),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _ListsWidget(now: now)),
                  SizedBox(width: gap),
                  const Expanded(child: _MatrixWidget()),
                ],
              ),
            ),
            SizedBox(height: gap),
            Expanded(child: _KanbanWidget(now: now)),
          ],
        ),
      ),
    );
  }
}

/// Shrinks [child] uniformly when the block is too low for it, keeping its
/// width, so nothing is cut on short screens.
class _FitInBlock extends StatelessWidget {
  const _FitInBlock({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: box.maxWidth, child: child),
        ),
      ),
    );
  }
}

// ─── Девять дел ──────────────────────────────────────────────────────────────

class _NineWidget extends ConsumerWidget {
  const _NineWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final things = ref.watch(nineThingsProvider).valueOrNull ?? const [];
    final done = things.where((t) => t.isCompleted).length;

    List<NineThing> ofSize(NineSize size) =>
        things.where((t) => t.size == size).toList()
          ..sort((a, b) => a.position.compareTo(b.position));

    return MinderBlock(
      onTap: () => context.push('/home/nine'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTab(title: l10n.homeNine, chevron: true),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 27),
            child: Row(
              children: [
                // Group widths follow the design: 90 / 117 / 117.
                Expanded(
                  flex: 90,
                  child: _NineGroup(
                    label: l10n.homeNineBig,
                    size: NineSize.big,
                    things: ofSize(NineSize.big),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 117,
                  child: _NineGroup(
                    label: l10n.homeNineMedium,
                    size: NineSize.medium,
                    things: ofSize(NineSize.medium),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  flex: 117,
                  child: _NineGroup(
                    label: l10n.homeNineSmall,
                    size: NineSize.small,
                    things: ofSize(NineSize.small),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CornerBadge(
            label: things.isEmpty
                ? l10n.homeNineEmpty
                : l10n.homeNineCompleted(done, NineSize.totalSlots),
          ),
        ],
      ),
    );
  }
}

class _NineGroup extends StatelessWidget {
  const _NineGroup({
    required this.label,
    required this.size,
    required this.things,
  });

  final String label;
  final NineSize size;
  final List<NineThing> things;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 36,
          child: Row(
            children: [
              for (var i = 0; i < size.slots; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Expanded(
                  child: _NineCell(thing: i < things.length ? things[i] : null),
                ),
              ],
            ],
          ),
        ),
        // As in the design, the label keeps its size and may be wider
        // than its group of cells (centred under it).
        SizedBox(
          height: 26,
          child: OverflowBox(
            maxWidth: double.infinity,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: context.text.body,
            ),
          ),
        ),
      ],
    );
  }
}

/// Empty slot: grey outline. Planned: lime outline. Done: lime fill.
class _NineCell extends StatelessWidget {
  const _NineCell({required this.thing});

  final NineThing? thing;

  @override
  Widget build(BuildContext context) {
    final done = thing?.isCompleted ?? false;
    final color = thing == null ? AppColors.grey : AppColors.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: done ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 2),
      ),
    );
  }
}

// ─── Списки ──────────────────────────────────────────────────────────────────

class _ListsWidget extends ConsumerWidget {
  const _ListsWidget({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lists = ref.watch(checklistsProvider).valueOrNull;
    final minute = minuteOfDay(now);
    final active = lists?.where((l) {
      if (!l.hasWindow) return false;
      return TimeWindow(l.windowStart!, l.windowEnd!).contains(minute);
    }).firstOrNull;

    final Widget content;
    if (lists == null) {
      content = const SizedBox.shrink();
    } else if (lists.isEmpty) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.homeListsCreateFirst,
            textAlign: TextAlign.center,
            style: context.text.body,
          ),
          const SizedBox(height: 18),
          AddButton(
            primary: false,
            width: 137,
            tooltip: l10n.newElementList,
            onPressed: () => CreateFlows.list(context, ref),
          ),
        ],
      );
    } else if (active != null) {
      final window = TimeWindow(active.windowStart!, active.windowEnd!);
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SkyIcon(daytime: window.isDaytime, size: 80),
          const SizedBox(height: 6),
          Text(
            active.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.body,
          ),
          Text(
            window.format(),
            style: context.text.labelAccent.copyWith(color: AppColors.grey),
          ),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.homeListsFree,
            textAlign: TextAlign.center,
            style: context.text.body,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.homeListsFreeHint,
            textAlign: TextAlign.center,
            style: context.text.labelAccent.copyWith(color: AppColors.grey),
          ),
        ],
      );
    }

    return MinderBlock(
      // The active list opens directly; otherwise the lists screen.
      onTap: () => active != null
          ? context.push('/checklists/${active.uid}')
          : context.go('/checklists'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTab(title: l10n.homeLists, chevron: true, fullWidth: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: _FitInBlock(child: content),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Матрица ─────────────────────────────────────────────────────────────────

class _MatrixWidget extends ConsumerWidget {
  const _MatrixWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tasks = ref.watch(matrixTasksProvider).valueOrNull ?? const [];
    int active(Quadrant q) =>
        tasks.where((t) => t.quadrant == q.id && !t.isCompleted).length;

    Widget square(Quadrant q) => _QuadrantSquare(
          count: active(q),
          color: q.urgency.color,
          onTap: () => context.push('/eisenhower/q/${q.id}'),
        );

    // The design draws this at 189 px; narrower columns scale it down.
    final diagram = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 41),
          child: Text(l10n.homeMatrixImportant, style: context.text.body),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 36,
              height: 130,
              child: Align(
                alignment: const Alignment(0, -0.85),
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(l10n.homeMatrixUrgent, style: context.text.body),
                ),
              ),
            ),
            const SizedBox(width: 5),
            SizedBox.square(
              dimension: 130,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    left: 65 - 7.5,
                    top: -1,
                    child: AppIcon(AppIcons.axisUp, size: 15),
                  ),
                  const Positioned(
                    left: -1,
                    top: 65 - 7.5,
                    child: AppIcon(AppIcons.axisLeft, size: 132),
                  ),
                  Positioned(
                    left: 5,
                    top: 5,
                    child: square(Quadrant.importantUrgent),
                  ),
                  Positioned(
                    left: 75,
                    top: 5,
                    child: square(Quadrant.importantNotUrgent),
                  ),
                  Positioned(
                    left: 5,
                    top: 75,
                    child: square(Quadrant.notImportantUrgent),
                  ),
                  Positioned(
                    left: 75,
                    top: 75,
                    child: square(Quadrant.notImportantNotUrgent),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    return MinderBlock(
      onTap: () => context.go('/eisenhower'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTab(title: l10n.homeMatrix, chevron: true, fullWidth: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 12, 12),
              child: FittedBox(fit: BoxFit.scaleDown, child: diagram),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuadrantSquare extends StatelessWidget {
  const _QuadrantSquare({
    required this.count,
    required this.color,
    required this.onTap,
  });

  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.block,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: color),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 50,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$count', style: context.text.number),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Канбан ──────────────────────────────────────────────────────────────────

class _KanbanWidget extends ConsumerWidget {
  const _KanbanWidget({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boards = ref.watch(boardsProvider).valueOrNull;
    final cards = ref.watch(allCardsProvider).valueOrNull ?? const [];
    final due = dashboardCards(cards, now);

    final Widget content;
    if (boards == null) {
      content = const SizedBox.shrink();
    } else if (boards.isEmpty) {
      content = _FitInBlock(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.homeKanbanAddFirst,
              textAlign: TextAlign.center,
              style: context.text.body,
            ),
            const SizedBox(height: 18),
            AddButton(
              primary: false,
              tooltip: l10n.newElementBoard,
              onPressed: () => CreateFlows.board(context, ref),
            ),
          ],
        ),
      );
    } else if (due.isEmpty) {
      content = _FitInBlock(
        child: Text(
          l10n.homeKanbanNothingDue,
          textAlign: TextAlign.center,
          style: context.text.body.copyWith(color: AppColors.grey),
        ),
      );
    } else {
      content = _DueCardList(cards: due);
    }

    return MinderBlock(
      onTap: () => context.go('/kanban'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTab(title: l10n.homeKanban, chevron: true),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _DueCardList extends StatefulWidget {
  const _DueCardList({required this.cards});

  final List<KanbanCard> cards;

  @override
  State<_DueCardList> createState() => _DueCardListState();
}

class _DueCardListState extends State<_DueCardList> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // «Индикатор скролла»: a thin grey bar at the right.
    return RawScrollbar(
      controller: _controller,
      thumbVisibility: true,
      thickness: 2,
      thumbColor: AppColors.grey,
      padding: const EdgeInsets.only(right: 31, top: 12, bottom: 12),
      child: ListView.separated(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(49, 12, 48, 12),
        itemCount: widget.cards.length,
        separatorBuilder: (_, __) => const SizedBox(height: 3),
        itemBuilder: (context, i) => _MiniCard(card: widget.cards[i]),
      ),
    );
  }
}

/// Compact kanban card: priority outline and a 3 px priority strip on top.
class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.card});

  final KanbanCard card;

  @override
  Widget build(BuildContext context) {
    final color =
        CardPriority.of(card.priority).urgency?.color ?? AppColors.grey;
    return Material(
      color: AppColors.block,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: color),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/kanban/${card.boardUid}/card/${card.uid}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: color),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 7, 16, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    card.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyCard,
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

class _DailyPlan extends ConsumerWidget {
  const _DailyPlan();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.l10n;
    final tasks =
        ref.watch(nineThingsProvider).valueOrNull ?? const <NineThing>[];
    final done = tasks.where((task) => task.isCompleted).length;
    final groups = {
      NineSize.big: labels.homeNineBig,
      NineSize.medium: labels.homeNineMedium,
      NineSize.small: labels.homeNineSmall,
    };
    return MinderBlock(
      child: Column(
        children: [
          ListTile(
            onTap: () => context.push('/home/nine'),
            title: Text(labels.homeNine, style: context.text.titleSection),
            trailing: const Icon(Icons.arrow_forward_rounded,
                color: AppColors.primary),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(labels.homeNineCompleted(done, tasks.length),
                  style: context.text.caption.copyWith(color: AppColors.grey)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: tasks.isEmpty ? 0 : done / tasks.length,
                backgroundColor: AppColors.darkened,
                borderRadius: BorderRadius.circular(8),
              ),
            ]),
          ),
          Expanded(
              child: ListView(
            primary: false,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              for (final group in groups.entries)
                _TaskGroup(
                    label: group.value,
                    tasks: tasks.where((t) => t.size == group.key).toList()
                      ..sort((a, b) => a.position.compareTo(b.position))),
            ],
          )),
          const Divider(height: 1),
          if (tasks.length < NineSize.totalSlots)
            ListTile(
              leading: const Icon(Icons.add, color: AppColors.primary),
              title: Text(labels.nineAdd),
              onTap: () => addNineThing(
                  context,
                  ref,
                  tasks,
                  groups.keys.firstWhere((size) =>
                      tasks.where((t) => t.size == size).length < size.slots)),
            ),
        ],
      ),
    );
  }
}

class _TaskGroup extends ConsumerWidget {
  const _TaskGroup({required this.label, required this.tasks});
  final String label;
  final List<NineThing> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
          child: Text(label,
              style: context.text.body.copyWith(color: AppColors.primary))),
      if (tasks.isEmpty)
        Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
            child: Text(context.l10n.homeNineEmpty,
                style: context.text.caption.copyWith(color: AppColors.grey))),
      for (final task in tasks)
        CheckboxListTile(
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          value: task.isCompleted,
          onChanged: (value) =>
              ref.read(nineRepositoryProvider).setDone(task.uid, value!),
          title: Text(task.title,
              style: context.text.body.copyWith(
                  color: task.isCompleted ? AppColors.grey : AppColors.white,
                  decoration:
                      task.isCompleted ? TextDecoration.lineThrough : null)),
        ),
    ]);
  }
}
