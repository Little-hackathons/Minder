import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:minder/shared/models/app_models.dart';

/// What a migration run did; logged on start.
class MigrationReport {
  MigrationReport({required this.fromVersion, required this.toVersion});

  final int fromVersion;
  final int toVersion;
  String? backupPath;

  @override
  String toString() =>
      'Migration v$fromVersion → v$toVersion; backup: ${backupPath ?? '—'}';
}

/// Data migrations that the schema change alone cannot do (moving values
/// between fields, merging records). Each runs once, by version.
///
/// History: v1 turned kanban columns into statuses and flattened sub-items,
/// v2 moved durations out of the «Утро» / «Вечер» item titles (see git
/// history). v3 dropped the legacy fields, which Isar does by itself when the
/// database opens with the new schema; the raw file is backed up first by
/// DatabaseService.backupBeforeLayoutChange.
abstract final class Migrations {
  /// Current data version. Bump it and add a step to [run] for every new
  /// data migration.
  static const currentVersion = 3;

  /// Brings the data up to [currentVersion]. Runs once per version: saves a
  /// compacted copy to [backupDir] first (when there is data), then runs all
  /// steps in one transaction, so a failure changes nothing.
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

    final hasData = await isar.kanbanBoards.count() > 0 ||
        await isar.checklists.count() > 0 ||
        await isar.eisenhowerTasks.count() > 0 ||
        await isar.nineThings.count() > 0;
    if (hasData) {
      report.backupPath = await _backup(isar, backupDir, from, now);
    }

    await isar.writeTxn(() async {
      // No data steps for v3: the schema change dropped the legacy fields.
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
}
