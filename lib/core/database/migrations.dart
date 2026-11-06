import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/title_duration.dart';
import 'package:minder/shared/models/app_models.dart';

// ─── Kanban: columns → three statuses ────────────────────────────────────────

/// Title of the old «done» column. Cards there were already marked completed;
/// the title check also covers any that were not.
bool isLegacyDoneColumnTitle(String title) {
  final t = title.trim().toLowerCase();
  return t == 'готово' || t == 'выполнено' || t == 'done';
}

/// Status of a card from the old column layout (the rule agreed before the
/// migration):
/// 1. completed, or lying in the «Готово» column → «Выполнено»;
/// 2. in the first column of its board → «Не начаты»;
/// 3. anywhere else (custom columns included) → «В работе».
/// A card whose column no longer exists counts as «Не начаты».
CardStatus legacyCardStatus({
  required bool isCompleted,
  required int? columnIndex,
  required String? columnTitle,
}) {
  if (isCompleted) return CardStatus.done;
  if (columnTitle != null && isLegacyDoneColumnTitle(columnTitle)) {
    return CardStatus.done;
  }
  if (columnIndex == null || columnIndex == 0) return CardStatus.notStarted;
  return CardStatus.inProgress;
}

/// New status and position of every card, keyed by card id. Inside a status
/// cards keep their old order: by column position, then by card position.
Map<Id, ({CardStatus status, int position})> planKanbanMigration({
  required List<KanbanColumn> columns,
  required List<KanbanCard> cards,
}) {
  final columnsByBoard = <String, List<KanbanColumn>>{};
  for (final column in columns) {
    columnsByBoard.putIfAbsent(column.boardUid, () => []).add(column);
  }
  final columnIndex = <String, int>{};
  final columnTitle = <String, String>{};
  for (final boardColumns in columnsByBoard.values) {
    boardColumns.sort((a, b) => a.position.compareTo(b.position));
    for (var i = 0; i < boardColumns.length; i++) {
      columnIndex[boardColumns[i].uid] = i;
      columnTitle[boardColumns[i].uid] = boardColumns[i].title;
    }
  }

  // board → status → cards, then sorted by (old column, old position).
  final groups = <String, Map<CardStatus, List<KanbanCard>>>{};
  for (final card in cards) {
    final status = legacyCardStatus(
      isCompleted: card.isCompleted,
      columnIndex: columnIndex[card.columnUid],
      columnTitle: columnTitle[card.columnUid],
    );
    groups
        .putIfAbsent(card.boardUid, () => {})
        .putIfAbsent(status, () => [])
        .add(card);
  }

  final plan = <Id, ({CardStatus status, int position})>{};
  for (final byStatus in groups.values) {
    for (final entry in byStatus.entries) {
      final list = entry.value
        ..sort((a, b) {
          final byColumn = (columnIndex[a.columnUid] ?? -1)
              .compareTo(columnIndex[b.columnUid] ?? -1);
          return byColumn != 0 ? byColumn : a.position.compareTo(b.position);
        });
      for (var i = 0; i < list.length; i++) {
        plan[list[i].id] = (status: entry.key, position: i);
      }
    }
  }
  return plan;
}

// ─── Runner ──────────────────────────────────────────────────────────────────

/// What a migration run did; logged and checked by the backup test.
class MigrationReport {
  MigrationReport({required this.fromVersion, required this.toVersion});

  final int fromVersion;
  final int toVersion;
  String? backupPath;
  final cardsByStatus = <CardStatus, int>{};
  int flattenedItems = 0;
  final movedDurations = <String>[];
  final skippedTitles = <String>[];

  @override
  String toString() =>
      'Migration v$fromVersion → v$toVersion; backup: ${backupPath ?? '—'}; '
      'cards: ${cardsByStatus.map((k, v) => MapEntry(k.name, v))}; '
      'flattened items: $flattenedItems; '
      'durations moved: ${movedDurations.length}; '
      'skipped: $skippedTitles';
}

abstract final class Migrations {
  /// Current data layout version. Bump it and add a step to [_steps] for
  /// every new migration.
  static const currentVersion = 2;

  /// Brings the database up to [currentVersion]. Runs once per version.
  ///
  /// Before changing anything it saves a compacted copy of the database to
  /// [backupDir] (only when there is data to protect). All steps run in one
  /// transaction: if any of them fails, nothing is changed.
  static Future<MigrationReport?> run(
    Isar isar, {
    required String backupDir,
    DateTime? now,
  }) async {
    final settings =
        await isar.appSettings.get(AppSettings.singletonId) ?? AppSettings();
    final from = settings.schemaVersion;
    if (from >= currentVersion) return null;

    final report =
        MigrationReport(fromVersion: from, toVersion: currentVersion);

    final hasData = await isar.kanbanCards.count() > 0 ||
        await isar.checklists.count() > 0 ||
        await isar.eisenhowerTasks.count() > 0 ||
        await isar.kanbanBoards.count() > 0;
    if (hasData) {
      report.backupPath = await _backup(isar, backupDir, from, now);
    }

    await isar.writeTxn(() async {
      if (from < 1) await _toV1(isar, report);
      if (from < 2) await _toV2(isar, report);
      settings.schemaVersion = currentVersion;
      await isar.appSettings.put(settings);
    });

    debugPrint(report.toString());
    return report;
  }

  static Future<String> _backup(
    Isar isar,
    String backupDir,
    int fromVersion,
    DateTime? now,
  ) async {
    await Directory(backupDir).create(recursive: true);
    final stamp = (now ?? DateTime.now())
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final path = '$backupDir${Platform.pathSeparator}'
        '${isar.name}_v${fromVersion}_$stamp.isar';
    await isar.copyToFile(path);
    return path;
  }

  /// v1: kanban columns → statuses; sub-items become plain items.
  static Future<void> _toV1(Isar isar, MigrationReport report) async {
    final columns = await isar.kanbanColumns.where().findAll();
    final cards = await isar.kanbanCards.where().findAll();
    final plan = planKanbanMigration(columns: columns, cards: cards);
    for (final card in cards) {
      final target = plan[card.id]!;
      card
        ..status = target.status
        ..position = target.position
        ..isCompleted = target.status == CardStatus.done;
      report.cardsByStatus.update(
        target.status,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    await isar.kanbanCards.putAll(cards);

    // Sub-items stay in their list, right after their parent.
    final items =
        await isar.checklistItems.filter().parentItemUidIsNotNull().findAll();
    for (final item in items) {
      item.parentItemUid = null;
    }
    await isar.checklistItems.putAll(items);
    report.flattenedItems = items.length;
    if (items.isNotEmpty) await _renumberItems(isar, items);
  }

  /// The two lists whose item titles carry their durations in brackets
  /// («Позавтракать (20 мин.)»). Picked by id so that no other list, even
  /// one with the same name, is ever touched. Absent on other installs.
  static const v2TitleDurationLists = {
    '10fe2596-3bd2-4902-9b43-d6c8402ab02c', // «Утро»
    'c41f2b22-1def-43b4-8a4e-b7d5f57a78ef', // «Вечер»
  };

  /// v2: moves «(20 мин.)» from item titles into the duration field, for the
  /// two lists above and only for items that have no duration yet. Titles
  /// whose brackets are not a plain duration stay as they are.
  static Future<void> _toV2(Isar isar, MigrationReport report) async {
    for (final listUid in v2TitleDurationLists) {
      final items = await isar.checklistItems
          .filter()
          .checklistUidEqualTo(listUid)
          .durationSecondsIsNull()
          .findAll();
      final changed = <ChecklistItem>[];
      for (final item in items) {
        final split = splitTitleDuration(item.title);
        if (split == null) {
          if (item.title.contains('(')) report.skippedTitles.add(item.title);
          continue;
        }
        report.movedDurations.add('${item.title} → ${split.title}');
        item
          ..title = split.title
          ..durationSeconds = split.seconds;
        changed.add(item);
      }
      await isar.checklistItems.putAll(changed);
    }
  }

  /// Gives every item of the affected lists a clean 0..n position so former
  /// sub-items do not share positions with top-level items.
  static Future<void> _renumberItems(
    Isar isar,
    List<ChecklistItem> touched,
  ) async {
    final listUids = touched.map((i) => i.checklistUid).toSet();
    for (final uid in listUids) {
      final all = await isar.checklistItems
          .filter()
          .checklistUidEqualTo(uid)
          .sortByPosition()
          .thenByCreatedAt()
          .findAll();
      for (var i = 0; i < all.length; i++) {
        all[i].position = i;
      }
      await isar.checklistItems.putAll(all);
    }
  }
}
