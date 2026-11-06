import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Creation flows shared by the FAB sheet, empty states and home widgets.
/// Each asks for a name, saves the record and opens it.
abstract final class CreateFlows {
  static Future<void> list(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final title = await showTextInputDialog(
      context,
      title: l10n.dialogNewListTitle,
      hint: l10n.dialogNewListHint,
      confirmLabel: l10n.commonCreate,
    );
    if (title == null) return;

    final isar = ref.read(isarProvider);
    final now = DateTime.now();
    final list = Checklist()
      ..uid = _uuid.v4()
      ..title = title
      ..colorValue = 0
      ..isTemplate = false
      ..isPinned = false
      ..createdAt = now
      ..updatedAt = now
      ..syncVersion = 1;
    await isar.writeTxn(() async {
      list.position = await isar.checklists.count();
      await isar.checklists.put(list);
    });
    if (context.mounted) context.push('/checklists/${list.uid}');
  }

  static Future<void> board(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final title = await showTextInputDialog(
      context,
      title: l10n.dialogNewBoardTitle,
      hint: l10n.dialogNewBoardHint,
      confirmLabel: l10n.commonCreate,
    );
    if (title == null) return;

    final isar = ref.read(isarProvider);
    final now = DateTime.now();
    final board = KanbanBoard()
      ..uid = _uuid.v4()
      ..title = title
      ..colorValue = 0
      ..createdAt = now
      ..updatedAt = now
      ..syncVersion = 1;
    await isar.writeTxn(() async {
      board.position = await isar.kanbanBoards.count();
      await isar.kanbanBoards.put(board);
      // Legacy columns: the old board screen still needs them until the
      // kanban screens are rewritten. Removed with the legacy schema.
      final titles = ['К выполнению', 'В процессе', 'Готово'];
      for (var i = 0; i < titles.length; i++) {
        await isar.kanbanColumns.put(
          KanbanColumn()
            ..uid = _uuid.v4()
            ..boardUid = board.uid
            ..title = titles[i]
            ..position = i
            ..colorValue = 0
            ..createdAt = now
            ..updatedAt = now
            ..syncVersion = 1,
        );
      }
    });
    if (context.mounted) context.push('/kanban/${board.uid}');
  }
}
