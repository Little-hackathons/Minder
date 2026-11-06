import 'package:minder/core/theme/app_colors.dart';
import 'package:minder/shared/models/app_models.dart';

/// Card priority as stored in [KanbanCard.priority].
enum CardPriority {
  none(0),
  low(1),
  medium(2),
  high(3);

  const CardPriority(this.value);
  final int value;

  static CardPriority of(int value) => CardPriority.values.firstWhere(
        (p) => p.value == value,
        orElse: () => CardPriority.none,
      );

  /// Высокий — 1 ступень, Средний — 3, Низкий — 4, Нет — нет ступени.
  Urgency? get urgency => switch (this) {
        CardPriority.high => Urgency.stage1,
        CardPriority.medium => Urgency.stage3,
        CardPriority.low => Urgency.stage4,
        CardPriority.none => null,
      };
}

DateTime _startOfDay(DateTime t) => DateTime(t.year, t.month, t.day);

/// Due today or tomorrow, or already overdue (date-only comparison).
bool isDueSoonOrOverdue(DateTime due, DateTime now) =>
    _startOfDay(due).isBefore(_startOfDay(now).add(const Duration(days: 2)));

/// Due before today.
bool isOverdue(DateTime due, DateTime now) =>
    _startOfDay(due).isBefore(_startOfDay(now));

/// Due today or tomorrow (not overdue).
bool isDueTodayOrTomorrow(DateTime due, DateTime now) =>
    isDueSoonOrOverdue(due, now) && !isOverdue(due, now);

/// Cards for the home widget: every board, not done, due today or tomorrow
/// or overdue. Sorted by deadline (so overdue first), then priority (high
/// first), then title.
List<KanbanCard> dashboardCards(Iterable<KanbanCard> cards, DateTime now) {
  final list = cards
      .where(
        (c) =>
            c.status != CardStatus.done &&
            c.dueDate != null &&
            isDueSoonOrOverdue(c.dueDate!, now),
      )
      .toList()
    ..sort((a, b) {
      final byDue = _startOfDay(a.dueDate!).compareTo(_startOfDay(b.dueDate!));
      if (byDue != 0) return byDue;
      final byPriority = b.priority.compareTo(a.priority);
      if (byPriority != 0) return byPriority;
      return a.title.compareTo(b.title);
    });
  return list;
}
