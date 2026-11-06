import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/nine/nine_dialogs.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_sheet.dart';

extension QuadrantL10n on Quadrant {
  /// «Важно\nСрочно» (cards on the matrix screen).
  String shortTitle(AppLocalizations l10n) => switch (this) {
        Quadrant.importantUrgent => l10n.quadrantShort1,
        Quadrant.importantNotUrgent => l10n.quadrantShort2,
        Quadrant.notImportantUrgent => l10n.quadrantShort3,
        Quadrant.notImportantNotUrgent => l10n.quadrantShort4,
      };

  /// «Важно и срочно» (quadrant screen, sheets).
  String title(AppLocalizations l10n) => switch (this) {
        Quadrant.importantUrgent => l10n.quadrantImportantUrgent,
        Quadrant.importantNotUrgent => l10n.quadrantImportantNotUrgent,
        Quadrant.notImportantUrgent => l10n.quadrantNotImportantUrgent,
        Quadrant.notImportantNotUrgent => l10n.quadrantNotImportantNotUrgent,
      };

  /// «Делай сейчас».
  String advice(AppLocalizations l10n) => switch (this) {
        Quadrant.importantUrgent => l10n.quadrantAdvice1,
        Quadrant.importantNotUrgent => l10n.quadrantAdvice2,
        Quadrant.notImportantUrgent => l10n.quadrantAdvice3,
        Quadrant.notImportantNotUrgent => l10n.quadrantAdvice4,
      };

  Color get color => urgency.color;
}

/// 2×2 grid icon with one cell filled in the quadrant's colour (Figma
/// 239:493): important-urgent top-left, as on the matrix screen.
class MiniMatrixIcon extends StatelessWidget {
  const MiniMatrixIcon({super.key, required this.highlight, this.size = 31});

  final Quadrant? highlight;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cell = size * 14.09 / 31;
    final gap = size - cell * 2;
    Widget square(Quadrant q) {
      final on = q == highlight;
      return Container(
        width: cell,
        height: cell,
        decoration: BoxDecoration(
          color: on ? q.color : null,
          borderRadius: BorderRadius.circular(2),
          border: on ? null : Border.all(color: AppColors.grey, width: 2),
        ),
      );
    }

    return SizedBox.square(
      dimension: size,
      child: Column(
        children: [
          Row(
            children: [
              square(Quadrant.importantUrgent),
              SizedBox(width: gap),
              square(Quadrant.importantNotUrgent),
            ],
          ),
          SizedBox(height: gap),
          Row(
            children: [
              square(Quadrant.notImportantUrgent),
              SizedBox(width: gap),
              square(Quadrant.notImportantNotUrgent),
            ],
          ),
        ],
      ),
    );
  }
}

/// «В работе»: the quadrant-coloured square with a lightning bolt that
/// replaces the checkbox (Figma 238:453).
class InWorkMark extends StatelessWidget {
  const InWorkMark({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.matrixInWorkHint,
      child: SizedBox.square(
        dimension: 36,
        child: Center(
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: const AppIcon(
              AppIcons.lightning,
              height: 18,
              color: AppColors.block,
            ),
          ),
        ),
      ),
    );
  }
}

/// «9» in a rounded square: the «Девять дел» option of the move sheet.
class NineIcon extends StatelessWidget {
  const NineIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 31,
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.grey, width: 2),
      ),
      alignment: Alignment.center,
      child: const AppIcon(
        AppIcons.nineGlyph,
        height: 20,
        color: AppColors.primary,
      ),
    );
  }
}

/// Where «Переместить» can send a task.
sealed class MoveTarget {
  const MoveTarget();
}

class MoveToNine extends MoveTarget {
  const MoveToNine();
}

class MoveToQuadrant extends MoveTarget {
  const MoveToQuadrant(this.quadrant);
  final Quadrant quadrant;
}

/// «Переместить в» (Figma 235:392): «Девять дел» and the other three
/// quadrants. The tab takes the current quadrant's colour.
Future<MoveTarget?> showMoveSheet(
  BuildContext context, {
  required Quadrant from,
  required bool canSendToNine,
}) {
  final l10n = context.l10n;
  return showMinderSheet<MoveTarget>(
    context,
    title: l10n.matrixMoveTitle,
    tabColor: from.color,
    tabTextColor: AppColors.block,
    children: [
      if (canSendToNine)
        SheetOption(
          icon: const NineIcon(),
          label: l10n.nineTitle,
          onTap: () => popSheet<MoveTarget>(context, const MoveToNine()),
        ),
      for (final q in Quadrant.values)
        if (q != from)
          SheetOption(
            icon: MiniMatrixIcon(highlight: q),
            label: q.title(l10n),
            color: q.color,
            onTap: () => popSheet<MoveTarget>(context, MoveToQuadrant(q)),
          ),
    ],
  );
}

/// Quadrant picker for «Задача матрицы» from the FAB.
Future<Quadrant?> showQuadrantPicker(BuildContext context) {
  final l10n = context.l10n;
  return showMinderSheet<Quadrant>(
    context,
    title: l10n.matrixChooseQuadrant,
    children: [
      for (final q in Quadrant.values)
        SheetOption(
          icon: MiniMatrixIcon(highlight: q),
          label: q.title(l10n),
          color: q.color,
          onTap: () => popSheet<Quadrant>(context, q),
        ),
    ],
  );
}

abstract final class MatrixFlows {
  /// Asks for a title and adds a task to [quadrant].
  static Future<void> addTask(
    BuildContext context,
    WidgetRef ref,
    Quadrant quadrant,
  ) async {
    final l10n = context.l10n;
    final title = await showTextInputDialog(
      context,
      title: l10n.matrixNewTaskTitle,
      hint: l10n.matrixNewTaskHint,
      confirmLabel: l10n.commonAdd,
    );
    if (title == null) return;
    await ref.read(matrixRepositoryProvider).add(quadrant, title);
  }

  /// FAB «Задача матрицы»: choose the quadrant, then the title.
  static Future<void> createFromFab(BuildContext context, WidgetRef ref) async {
    final quadrant = await showQuadrantPicker(context);
    if (quadrant == null || !context.mounted) return;
    await addTask(context, ref, quadrant);
  }

  /// «Переместить → Девять дел»: size and time for the task, or «Все слоты
  /// заняты» when there is no free slot at all.
  static Future<void> sendToNine(
    BuildContext context,
    WidgetRef ref,
    EisenhowerTask task,
  ) async {
    final things = ref.read(nineThingsProvider).valueOrNull ?? const [];
    final free = {for (final s in NineSize.values) s: freeSlots(things, s)};
    if (free.values.every((n) => n <= 0)) {
      await showSlotsFullDialog(context);
      return;
    }
    final result = await showNineThingDialog(
      context,
      title: task.title,
      freeSlots: free,
    );
    if (result is! NineSaved) return;
    try {
      await ref.read(nineRepositoryProvider).add(
            title: result.title,
            size: result.size,
            durationSeconds: result.durationSeconds,
            taskUid: task.uid,
          );
    } on NoFreeSlotException {
      if (context.mounted) await showSlotsFullDialog(context);
    }
  }

  static Future<void> delete(
    BuildContext context,
    WidgetRef ref,
    EisenhowerTask task, {
    required bool inWork,
  }) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: inWork ? l10n.matrixDeleteInWork : l10n.confirmIrreversible,
      confirmLabel: l10n.commonDelete,
    );
    if (ok) await ref.read(matrixRepositoryProvider).delete(task.uid);
  }
}
