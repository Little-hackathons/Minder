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

/// Board label on the boards screen, computed from the board's active cards
/// (not «Выполнено»). Checked top to bottom, the first match wins.
enum BoardLabel {
  /// An overdue card, or a high-priority card due today/tomorrow.
  important(Urgency.stage1),

  /// Any other card due today/tomorrow.
  deadlines(Urgency.stage2),

  /// At least [manyTasksThreshold] cards «В работе».
  manyTasks(Urgency.stage3),

  /// Everything else.
  noProblems(Urgency.stage4);

  const BoardLabel(this.urgency);
  final Urgency urgency;

  static const manyTasksThreshold = 5;
}

BoardLabel boardLabel(Iterable<KanbanCard> cards, DateTime now) {
  final active = cards.where((c) => c.status != CardStatus.done).toList();
  bool soon(KanbanCard c) =>
      c.dueDate != null && isDueTodayOrTomorrow(c.dueDate!, now);

  if (active.any(
    (c) =>
        (c.dueDate != null && isOverdue(c.dueDate!, now)) ||
        (c.priority == CardPriority.high.value && soon(c)),
  )) {
    return BoardLabel.important;
  }
  if (active.any(soon)) return BoardLabel.deadlines;
  final inProgress =
      active.where((c) => c.status == CardStatus.inProgress).length;
  if (inProgress >= BoardLabel.manyTasksThreshold) return BoardLabel.manyTasks;
  return BoardLabel.noProblems;
}

/// Colour of a deadline: red when overdue, orange for today/tomorrow,
/// null (neutral) otherwise.
Urgency? deadlineUrgency(DateTime due, DateTime now) {
  if (isOverdue(due, now)) return Urgency.stage1;
  if (isDueTodayOrTomorrow(due, now)) return Urgency.stage2;
  return null;
}
