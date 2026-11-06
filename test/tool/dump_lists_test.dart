// ignore_for_file: avoid_print

// Prints lists and item titles of a database COPY (MINDER_BACKUP).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/shared/models/app_models.dart';

void main() {
  final backup = Platform.environment['MINDER_BACKUP'];
  test('dump lists', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('minder_dump_');
    await File(backup!).copy('${dir.path}/${DatabaseService.name}.isar');
    final isar = await DatabaseService.open(dir.path);
    for (final list in await isar.checklists.where().findAll()) {
      print('LIST ${list.uid} «${list.title}»');
      final items = await isar.checklistItems
          .filter()
          .checklistUidEqualTo(list.uid)
          .sortByPosition()
          .findAll();
      for (final i in items) {
        print('  ITEM «${i.title}» dur=${i.durationSeconds}');
      }
    }
    await isar.close(deleteFromDisk: true);
  }, skip: backup == null ? 'MINDER_BACKUP not set' : false);
}
