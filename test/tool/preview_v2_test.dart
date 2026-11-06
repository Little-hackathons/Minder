// ignore_for_file: avoid_print

// Dry run of migration v2 on a COPY of a backup (MINDER_BACKUP): prints every
// changed item and checks that nothing else changed.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:minder/core/logic/durations.dart';
import 'package:minder/shared/models/app_models.dart';

const _ru = (hour: 'ч', minute: 'мин', second: 'сек');

void main() {
  final backup = Platform.environment['MINDER_BACKUP'];
  test('preview v2', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('minder_v2_');
    await File(backup!).copy('${dir.path}/${DatabaseService.name}.isar');
    final isar = await DatabaseService.open(dir.path);

    final before = {
      for (final i in await isar.checklistItems.where().findAll())
        i.uid: (
          list: i.checklistUid,
          title: i.title,
          d: i.durationSeconds,
          done: i.isCompleted,
          pos: i.position
        ),
    };
    final cards = await isar.kanbanCards.where().findAll();
    final cardsBefore = {
      for (final c in cards)
        c.uid: '${c.title}|${c.status}|${c.position}|${c.dueDate}'
    };
    final tasksBefore = {
      for (final t in await isar.eisenhowerTasks.where().findAll())
        t.uid: '${t.title}|${t.quadrant}|${t.isCompleted}'
    };
    final listsBefore = {
      for (final l in await isar.checklists.where().findAll()) l.uid: l.title
    };

    final report = await Migrations.run(isar, backupDir: '${dir.path}/backups');
    print('REPORT $report');

    var changed = 0;
    for (final i in await isar.checklistItems.where().findAll()) {
      final b = before[i.uid]!;
      expect(i.checklistUid, b.list);
      expect(i.isCompleted, b.done);
      expect(i.position, b.pos);
      if (i.title != b.title || i.durationSeconds != b.d) {
        changed++;
        expect(Migrations.v2TitleDurationLists, contains(i.checklistUid));
        print(
            'CHANGE «${b.title}» → «${i.title}» + ${formatDuration(i.durationSeconds!, _ru)}');
      }
    }
    expect((await isar.checklistItems.count()), before.length);
    expect({
      for (final c in await isar.kanbanCards.where().findAll())
        c.uid: '${c.title}|${c.status}|${c.position}|${c.dueDate}'
    }, cardsBefore);
    expect({
      for (final t in await isar.eisenhowerTasks.where().findAll())
        t.uid: '${t.title}|${t.quadrant}|${t.isCompleted}'
    }, tasksBefore);
    expect({
      for (final l in await isar.checklists.where().findAll()) l.uid: l.title
    }, listsBefore);
    print('CHANGED $changed items; everything else identical');
    await isar.close(deleteFromDisk: true);
  }, skip: backup == null ? 'MINDER_BACKUP not set' : false);
}
