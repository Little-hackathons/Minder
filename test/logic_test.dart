import 'package:flutter_test/flutter_test.dart';
import 'package:minder/core/logic/durations.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/shared/models/app_models.dart';

const _ru = (hour: 'ч', minute: 'мин', second: 'сек');

KanbanCard _card(
  String title, {
  DateTime? due,
  int priority = 0,
  CardStatus status = CardStatus.notStarted,
}) =>
    KanbanCard()
      ..uid = title
      ..title = title
      ..boardUid = 'b'
      ..columnUid = ''
      ..description = ''
      ..position = 0
      ..priority = priority
      ..colorValue = 0
      ..dueDate = due
      ..isCompleted = status == CardStatus.done
      ..status = status
      ..createdAt = DateTime(2026)
      ..updatedAt = DateTime(2026)
      ..syncVersion = 1;

void main() {
  group('formatDuration', () {
    test('uses units without dots and at most two parts', () {
      expect(formatDuration(30, _ru), '30 сек');
      expect(formatDuration(60, _ru), '1 мин');
      expect(formatDuration(90, _ru), '1 мин 30 сек');
      expect(formatDuration(15 * 60, _ru), '15 мин');
      expect(formatDuration(2 * 3600, _ru), '2 ч');
      expect(formatDuration(3 * 3600 + 25 * 60, _ru), '3 ч 25 мин');
      expect(formatDuration(3 * 3600 + 25 * 60 + 10, _ru), '3 ч 25 мин');
    });

    test('remaining time sums only unfinished items', () {
      final items = [(60, false), (120, true), (null, false), (30, false)];
      expect(
        remainingSeconds<(int?, bool)>(
          items,
          isDone: (i) => i.$2,
          duration: (i) => i.$1,
        ),
        90,
      );
    });
  });

  group('TimeWindow', () {
    test('contains its start but not its end', () {
      const w = TimeWindow(7 * 60, 11 * 60);
      expect(w.contains(7 * 60), isTrue);
      expect(w.contains(10 * 60 + 59), isTrue);
      expect(w.contains(11 * 60), isFalse);
      expect(w.contains(6 * 60 + 59), isFalse);
    });

    test('formats midnight at the end as 0:00', () {
      expect(const TimeWindow(19 * 60, 1440).format(), '19:00-0:00');
      expect(const TimeWindow(7 * 60, 11 * 60).format(), '7:00-11:00');
      expect(const TimeWindow(9 * 60 + 5, 9 * 60 + 30).format(), '9:05-9:30');
    });

    test('a window can cross midnight', () {
      const w = TimeWindow(22 * 60, 2 * 60);
      expect(w.crossesMidnight, isTrue);
      expect(w.contains(23 * 60), isTrue);
      expect(w.contains(60), isTrue);
      expect(w.contains(3 * 60), isFalse);
      expect(w.contains(21 * 60), isFalse);
    });

    test('touching windows do not overlap, crossing ones do', () {
      const morning = TimeWindow(7 * 60, 11 * 60);
      expect(morning.overlaps(const TimeWindow(11 * 60, 12 * 60)), isFalse);
      expect(morning.overlaps(const TimeWindow(5 * 60, 7 * 60)), isFalse);
      expect(morning.overlaps(const TimeWindow(10 * 60, 12 * 60)), isTrue);
      expect(morning.overlaps(const TimeWindow(8 * 60, 9 * 60)), isTrue);

      const evening = TimeWindow(19 * 60, 1440);
      const night = TimeWindow(23 * 60, 6 * 60);
      expect(evening.overlaps(night), isTrue);
      expect(night.overlaps(const TimeWindow(5 * 60, 7 * 60)), isTrue);
      expect(night.overlaps(morning), isFalse);
      expect(evening.overlaps(const TimeWindow(0, 60)), isFalse);
    });

    test('sun from 4:00 to 15:59, moon otherwise', () {
      expect(const TimeWindow(4 * 60, 5 * 60).isDaytime, isTrue);
      expect(const TimeWindow(15 * 60 + 59, 17 * 60).isDaytime, isTrue);
      expect(const TimeWindow(16 * 60, 17 * 60).isDaytime, isFalse);
      expect(const TimeWindow(3 * 60, 5 * 60).isDaytime, isFalse);
    });
  });

  group('dashboardCards', () {
    final now = DateTime(2026, 11, 6, 15, 30);

    test('keeps overdue, today and tomorrow; skips done and later', () {
      final cards = [
        _card('later', due: DateTime(2026, 11, 8)),
        _card('none'),
        _card('done', due: DateTime(2026, 11, 6), status: CardStatus.done),
        _card('tomorrow', due: DateTime(2026, 11, 7, 23, 59)),
        _card('today', due: DateTime(2026, 11, 6)),
        _card('overdue', due: DateTime(2026, 11, 1)),
      ];
      expect(
        dashboardCards(cards, now).map((c) => c.title),
        ['overdue', 'today', 'tomorrow'],
      );
    });

    test('same day sorts by priority, high first', () {
      final day = DateTime(2026, 11, 7);
      final cards = [
        _card('low', due: day, priority: 1),
        _card('high', due: day, priority: 3),
        _card('none', due: day),
        _card('medium', due: day, priority: 2),
      ];
      expect(
        dashboardCards(cards, now).map((c) => c.title),
        ['high', 'medium', 'low', 'none'],
      );
    });
  });
}
