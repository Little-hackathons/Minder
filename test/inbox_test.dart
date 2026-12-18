import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/features/inbox/inbox_screen.dart';
import 'helpers.dart';

void main() {
  test('A full day preserves the entry and retry moves it exactly once',
      () async {
    final db = await openTestIsar();
    await captureEntry(db, '   ');
    await captureEntry(db, '  Task  ');
    final entry = (await db.inboxEntrys.where().findAll()).single;
    expect(entry.text, 'Task');
    final repo = NineRepository(db);
    await repo.add(title: 'Busy', size: NineSize.big, durationSeconds: 60);
    Future<void> move(NineSize size) => repo.add(
        title: entry.text, size: size, durationSeconds: 60, entryId: entry.id);
    await expectLater(move(NineSize.big), throwsA(isA<NoFreeSlotException>()));
    expect(await db.inboxEntrys.count(), 1);
    await move(NineSize.small);
    await expectLater(move(NineSize.small), throwsStateError);
    expect(await db.inboxEntrys.count(), 0);
    expect(await db.nineThings.count(), 2);
  });
  test('Scheduled notes, trash and archive stay separate', () async {
    final db = await openTestIsar();
    await captureEntry(db, 'A');
    final e = (await db.inboxEntrys.where().findAll()).single;
    final day = DateTime(2026, 12, 19);
    expect(pending(e), true);
    e.scheduledFor = day;
    expect(Folder.today.matches(e, day), true);
    expect(Folder.today.matches(e, DateTime(2026, 12, 20)), false);
    expect(Folder.scheduled.matches(e, day), true);
    e.archived = true;
    expect(Folder.archive.matches(e, day), true);
    e.trashed = true;
    expect(Folder.values.where((f) => f.matches(e, day)), [Folder.trash]);
  });
}
