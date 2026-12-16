import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/action_panel.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';
import 'package:minder/shared/widgets/task_row.dart';

/// One quadrant with its tasks (Figma 224:164): back, title, advice in the
/// quadrant colour, «+», and the task list. Tasks sent to «Девять дел» show
/// the lightning instead of a checkbox.
class QuadrantScreen extends ConsumerStatefulWidget {
  const QuadrantScreen({super.key, required this.quadrant});

  final Quadrant quadrant;

  @override
  ConsumerState<QuadrantScreen> createState() => _QuadrantScreenState();
}

class _QuadrantScreenState extends ConsumerState<QuadrantScreen> {
  String? _panelFor;

  Quadrant get _q => widget.quadrant;

  Future<void> _move(EisenhowerTask task, bool inWork) async {
    final target = await showMoveSheet(
      context,
      from: _q,
      canSendToNine: !inWork && !task.isCompleted,
    );
    if (!mounted || target == null) return;
    setState(() => _panelFor = null);
    switch (target) {
      case MoveToNine():
        await MatrixFlows.sendToNine(context, ref, task);
      case MoveToQuadrant(:final quadrant):
        await ref.read(matrixRepositoryProvider).move(task.uid, quadrant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = _q.color;
    final all = ref.watch(matrixTasksProvider).valueOrNull ?? const [];
    final inWork = ref.watch(inWorkTaskUidsProvider);
    final tasks = quadrantTasks(all, _q);
    final bottom = MediaQuery.viewPaddingOf(context).bottom +
        16 +
        AppSpacing.bottomNavHeight +
        AppSpacing.blockGap;

    return MinderScaffold(
      header: TopLevelHeader(title: l10n.matrixTitle),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          AppSpacing.blockGap,
          AppSpacing.screenEdge,
          bottom,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.block,
            borderRadius: BorderRadius.circular(AppRadius.block),
            border: Border.all(color: color, width: 2),
          ),
          // Content stays inside the 2 px outline and is clipped to its
          // rounded corners, so scrolled rows never cover the frame.
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.block - 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 22, 18, 12),
                    child: Row(
                      children: [
                        SizedBox.square(
                          dimension: 48,
                          child: IconButton(
                            tooltip: l10n.commonBack,
                            padding: EdgeInsets.zero,
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go('/eisenhower'),
                            icon: const AppIcon(
                              AppIcons.back,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_q.title(l10n),
                                  style: context.text.titleSection),
                              Text(
                                _q.advice(l10n),
                                style: context.text.labelAccent.copyWith(
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ColoredAddButton(
                          color: color,
                          tooltip: l10n.matrixAddTask,
                          onPressed: () =>
                              MatrixFlows.addTask(context, ref, _q),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: tasks.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                l10n.matrixQuadrantEmpty,
                                textAlign: TextAlign.center,
                                style: context.text.body.copyWith(
                                  color: AppColors.grey,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(7, 4, 4, 16),
                            itemCount: tasks.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox.shrink(),
                            itemBuilder: (context, i) {
                              final task = tasks[i];
                              final working = inWork.contains(task.uid);
                              return PanelSwitcher(
                                key: ValueKey(task.uid),
                                open: _panelFor == task.uid,
                                panel: ActionPanel(
                                  color: color,
                                  bordered: true,
                                  onClose: () =>
                                      setState(() => _panelFor = null),
                                  actions: [
                                    PanelAction(
                                      icon: AppIcons.move,
                                      label: l10n.matrixMove,
                                      onTap: () => _move(task, working),
                                    ),
                                    PanelAction(
                                      icon: AppIcons.trash,
                                      label: l10n.commonDelete,
                                      onTap: () async {
                                        setState(() => _panelFor = null);
                                        await MatrixFlows.delete(
                                          context,
                                          ref,
                                          task,
                                          inWork: working,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                row: _TaskLine(
                                  task: task,
                                  color: color,
                                  inWork: working,
                                  onToggle: (v) => ref
                                      .read(matrixRepositoryProvider)
                                      .setDone(task.uid, v),
                                  onMore: () =>
                                      setState(() => _panelFor = task.uid),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A task inside the quadrant block: no plate of its own, as in the design.
class _TaskLine extends StatelessWidget {
  const _TaskLine({
    required this.task,
    required this.color,
    required this.inWork,
    required this.onToggle,
    required this.onMore,
  });

  final EisenhowerTask task;
  final Color color;
  final bool inWork;
  final ValueChanged<bool> onToggle;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    // Compact rows as in the design: 36 px for a one-line task.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Row(
        children: [
          if (inWork)
            InWorkMark(color: color)
          else
            MinderCheckbox(
              value: done,
              checkedColor: color,
              semanticLabel: task.title,
              hitSize: 36,
              onChanged: onToggle,
            ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                task.title,
                style: context.text.body.copyWith(
                  color: done ? AppColors.grey : AppColors.white,
                  decoration: done ? TextDecoration.lineThrough : null,
                  decorationColor: AppColors.grey,
                ),
              ),
            ),
          ),
          KebabButton(
            onPressed: onMore,
            tooltip: context.l10n.commonMore,
            color: AppColors.white,
            minHeight: 36,
          ),
        ],
      ),
    );
  }
}

/// The «+» square in the quadrant colour (Figma 224:365).
class _ColoredAddButton extends StatelessWidget {
  const _ColoredAddButton({
    required this.color,
    required this.onPressed,
    required this.tooltip,
  });

  final Color color;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const SizedBox.square(
            dimension: 54,
            child: Center(
              child: AppIcon(AppIcons.plus, size: 26, color: AppColors.block),
            ),
          ),
        ),
      ),
    );
  }
}
