import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:path_provider/path_provider.dart';

/// Opens the app database. Reads and writes go through the providers and
/// repositories in lib/data.
class DatabaseService {
  static DatabaseService? _instance;
  static Isar? _isar;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Isar get db {
    if (_isar == null) throw Exception('Database not initialized');
    return _isar!;
  }

  /// Every collection of the app database.
  static const schemas = [
    KanbanBoardSchema,
    KanbanCardSchema,
    ChecklistSchema,
    ChecklistItemSchema,
    EisenhowerTaskSchema,
    NineThingSchema,
    AppSettingsSchema,
    InboxEntrySchema,
  ];

  // DO NOT RENAME: the name is the database file on the device.
  // A new name opens an empty database next to the existing data.
  static const name = 'vasion_db';

  /// Tag of the schema in app_models.dart. Change it with every change of
  /// that file: when it differs from the one stored next to the database,
  /// the raw file is copied to backups/ before Isar opens (and adapts) it.
  static const layout = 'v4-inbox';

  static const _layoutFile = 'layout.txt';

  /// Opens the database in [directory] (also used by tests on a copy).
  static Future<Isar> open(String directory) {
    return Isar.open(
      schemas,
      directory: directory,
      name: name,
      compactOnLaunch: const CompactCondition(
        minFileSize: 8 * 1024 * 1024,
        minBytes: 1 * 1024 * 1024,
        minRatio: 1.2,
      ),
    );
  }

  /// Backs up the database file, unchanged, when the schema is about to
  /// change. Returns the backup path, or null when nothing was copied (same
  /// layout or no database yet).
  static Future<String?> backupBeforeLayoutChange(
    String directory, {
    DateTime? now,
  }) async {
    final sep = Platform.pathSeparator;
    final dbFile = File('$directory$sep$name.isar');
    final tagFile = File('$directory$sep$_layoutFile');
    final stored = await tagFile.exists() ? await tagFile.readAsString() : null;
    if (stored?.trim() == layout || !await dbFile.exists()) return null;

    final backups = Directory('$directory${sep}backups');
    await backups.create(recursive: true);
    final stamp = (now ?? DateTime.now())
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final path = '${backups.path}$sep${name}_before_${layout}_$stamp.isar';
    await dbFile.copy(path);
    debugPrint('Database backed up before layout change: $path');
    return path;
  }

  /// Remembers that the database now has [layout].
  static Future<void> markLayout(String directory) => File(
        '$directory${Platform.pathSeparator}$_layoutFile',
      ).writeAsString(layout);

  Future<void> init() async {
    if (_isar != null) return;

    final dir = (await getApplicationDocumentsDirectory()).path;
    await backupBeforeLayoutChange(dir);
    final isar = await open(dir);
    // Data migrations run once per schema version.
    await Migrations.run(
      isar,
      backupDir: '$dir${Platform.pathSeparator}backups',
    );
    await markLayout(dir);
    _isar = isar;
  }
}
