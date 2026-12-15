import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/database/migrations.dart';
import 'package:minder/shared/models/app_models.dart';

void main() {
  setUpAll(() => Isar.initializeIsarCore(download: true));

  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('minder_migration_');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  group('backupBeforeLayoutChange', () {
    test('no database yet: nothing to back up', () async {
      expect(await DatabaseService.backupBeforeLayoutChange(dir.path), isNull);
    });

    test('copies the raw file once per layout', () async {
      final isar = await DatabaseService.open(dir.path);
      await isar.close();

      final backup = await DatabaseService.backupBeforeLayoutChange(dir.path);
      expect(backup, isNotNull);
      expect(File(backup!).lengthSync(), greaterThan(0));

      await DatabaseService.markLayout(dir.path);
      expect(await DatabaseService.backupBeforeLayoutChange(dir.path), isNull);
    });
  });

  group('Migrations.run', () {
    test('records the version once, backing up existing data', () async {
      final isar = await DatabaseService.open(dir.path);
      final now = DateTime(2026, 12, 15);
      await isar.writeTxn(
        () => isar.checklists.put(
          Checklist()
            ..uid = 'l'
            ..title = 'Утро'
            ..createdAt = now
            ..updatedAt = now,
        ),
      );
      final backups = '${dir.path}/backups';

      final report = await Migrations.run(isar, backupDir: backups, now: now);
      expect(report!.toVersion, Migrations.currentVersion);
      expect(File(report.backupPath!).existsSync(), isTrue);
      expect(
        (await isar.appSettings.get(AppSettings.singletonId))!.schemaVersion,
        Migrations.currentVersion,
      );

      expect(await Migrations.run(isar, backupDir: backups), isNull);
      await isar.close();
    });

    test('a fresh install only records the version', () async {
      final isar = await DatabaseService.open(dir.path);
      final report =
          await Migrations.run(isar, backupDir: '${dir.path}/backups');
      expect(report!.backupPath, isNull);
      await isar.close();
    });
  });
}
