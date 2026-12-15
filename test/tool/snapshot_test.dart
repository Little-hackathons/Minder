// ignore_for_file: avoid_print

// Writes a JSON snapshot of everything the app shows (only fields the
// current schema keeps) from a database COPY, to compare before/after a
// schema change:
//   MINDER_BACKUP=db.isar MINDER_SNAPSHOT=out.json flutter test test/tool/snapshot_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/shared/models/app_models.dart';

void main() {
  final backup = Platform.environment['MINDER_BACKUP'];
  final out = Platform.environment['MINDER_SNAPSHOT'];
  test('snapshot', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('minder_snap_');
    await File(backup!).copy('${dir.path}/${DatabaseService.name}.isar');
    final isar = await DatabaseService.open(dir.path);

    List<T> sorted<T>(List<T> l, String Function(T) key) =>
        l..sort((a, b) => key(a).compareTo(key(b)));

    final data = {
      'boards': [
        for (final b
            in sorted(await isar.kanbanBoards.where().findAll(), (b) => b.uid))
          [b.uid, b.title, b.position],
      ],
      'cards': [
        for (final c
            in sorted(await isar.kanbanCards.where().findAll(), (c) => c.uid))
          [
            c.uid,
            c.boardUid,
            c.title,
            c.description,
            c.status.name,
            c.position,
            c.priority,
            c.dueDate?.toIso8601String()
          ],
      ],
      'lists': [
        for (final l
            in sorted(await isar.checklists.where().findAll(), (l) => l.uid))
          [l.uid, l.title, l.position, l.windowStart, l.windowEnd],
      ],
      'items': [
        for (final i in sorted(
            await isar.checklistItems.where().findAll(), (i) => i.uid))
          [
            i.uid,
            i.checklistUid,
            i.title,
            i.isCompleted,
            i.position,
            i.durationSeconds
          ],
      ],
      'tasks': [
        for (final t in sorted(
            await isar.eisenhowerTasks.where().findAll(), (t) => t.uid))
          [t.uid, t.title, t.quadrant, t.isCompleted, t.position],
      ],
      'nine': [
        for (final n
            in sorted(await isar.nineThings.where().findAll(), (n) => n.uid))
          [
            n.uid,
            n.title,
            n.size.name,
            n.durationSeconds,
            n.isCompleted,
            n.position,
            n.eisenhowerTaskUid
          ],
      ],
      'settings': [
        for (final s in await isar.appSettings.where().findAll())
          [s.languageCode],
      ],
    };
    await File(out!)
        .writeAsString(const JsonEncoder.withIndent(' ').convert(data));
    print('SNAPSHOT ${data.map((k, v) => MapEntry(k, v.length))}');
    await isar.close(deleteFromDisk: true);
  },
      skip: backup == null || out == null
          ? 'MINDER_BACKUP/MINDER_SNAPSHOT not set'
          : false);
}
