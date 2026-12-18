import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// Stack quadrants on phones so titles and task previews can wrap.
class EisenhowerScreen extends ConsumerWidget {
  const EisenhowerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(matrixTasksProvider).valueOrNull ?? const [];
    final inWork = ref.watch(inWorkTaskUidsProvider);
    final wide = wideLayout(context);
    final l = context.l10n;
    Widget cell(Quadrant q) {
      final items =
          tasks.where((t) => t.quadrant == q.id && !t.isCompleted).toList();
      final working = items.where((t) => inWork.contains(t.uid)).length;
      return Material(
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
                        if (items.isNotEmpty) const SizedBox(height: 18),
                        for (final t in items.take(3))
                          Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(t.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 15))),
                        if (wide) const Spacer(),
                        if (items.isNotEmpty)
                          Text(l.matrixInWork(working, items.length),
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.grey)),
                      ]))));
    }

    return MinderScaffold(
        background: false,
        header: TopLevelHeader(
            title: l.matrixTitle,
            desktopAction: FilledButton.tonalIcon(
                onPressed: () => MatrixFlows.createFromFab(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l.newElementMatrixTask,
                    style: const TextStyle(fontSize: 15)))),
        body: ListView(
            padding: EdgeInsets.fromLTRB(wide ? 24 : 16, 8, wide ? 24 : 16,
                MinderScaffold.navInset(context)),
            children: [
              if (!wide)
                for (final q in Quadrant.values) ...[
                  IntrinsicHeight(child: cell(q)),
                  const SizedBox(height: 12),
                ]
              else
                for (final pair in [
                  [Quadrant.importantUrgent, Quadrant.importantNotUrgent],
                  [Quadrant.notImportantUrgent, Quadrant.notImportantNotUrgent]
                ]) ...[
                  IntrinsicHeight(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                        Expanded(child: cell(pair.first)),
                        const SizedBox(width: 16),
                        Expanded(child: cell(pair.last))
                      ])),
                  const SizedBox(height: 16),
                ],
            ]));
  }
}
