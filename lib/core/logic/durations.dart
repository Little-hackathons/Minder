/// Unit labels for [formatDuration]; taken from the localisation.
typedef DurationUnits = ({String hour, String minute, String second});

/// «3 ч 25 мин», «2 ч», «15 мин», «1 мин 30 сек», «30 сек» — units without
/// dots, the two largest non-zero parts only.
String formatDuration(int seconds, DurationUnits units) {
  if (seconds <= 0) return '0 ${units.minute}';
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (h > 0) {
    return m > 0 ? '$h ${units.hour} $m ${units.minute}' : '$h ${units.hour}';
  }
  if (m > 0) {
    return s > 0
        ? '$m ${units.minute} $s ${units.second}'
        : '$m ${units.minute}';
  }
  return '$s ${units.second}';
}

/// «Осталось»: the sum of durations of the items that are not done yet.
/// Items without a duration count as zero.
int remainingSeconds<T>(
  Iterable<T> items, {
  required bool Function(T) isDone,
  required int? Function(T) duration,
}) {
  var total = 0;
  for (final item in items) {
    if (!isDone(item)) total += duration(item) ?? 0;
  }
  return total;
}
