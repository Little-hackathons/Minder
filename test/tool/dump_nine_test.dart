// ignore_for_file: avoid_print

// Prints «Девять дел» items and tasks in work from a database COPY
// (MINDER_BACKUP).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/shared/models/app_models.dart';

void main() {
  final backup = Platform.environment['MINDER_BACKUP'];
  test('dump nine', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('minder_nine_');
    await File(backup!).copy('${dir.path}/${DatabaseService.name}.isar');
    final isar = await DatabaseService.open(dir.path);
    final things = await isar.nineThings.where().findAll();
    print('NINE count=${things.length}');
    for (final t in things) {
      print(
          'NINE «${t.title}» ${t.size.name} ${t.durationSeconds}s done=${t.isCompleted} task=${t.eisenhowerTaskUid}');
    }
    await isar.close(deleteFromDisk: true);
  }, skip: backup == null ? 'MINDER_BACKUP not set' : false);
}
