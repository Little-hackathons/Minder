/// A daily time window of a list, in minutes from midnight.
///
/// [end] may be 1440 (midnight at the end of the day, shown as «0:00») and
/// may be smaller than [start] for a window that crosses midnight
/// (22:00–2:00). Touching windows (…–11:00 and 11:00–…) do not overlap.
class TimeWindow {
  const TimeWindow(this.start, this.end)
      : assert(start >= 0 && start < minutesPerDay),
        assert(end > 0 && end <= minutesPerDay),
        assert(start != end % minutesPerDay);

  static const minutesPerDay = 1440;

  final int start;
  final int end;

  bool get crossesMidnight => end < start;

  /// The window as one or two [a, b) ranges inside a single day.
  List<(int, int)> get _ranges =>
      crossesMidnight ? [(start, minutesPerDay), (0, end)] : [(start, end)];

  /// Whether [minuteOfDay] (0–1439) is inside the window. The start minute
  /// belongs to the window, the end minute does not.
  bool contains(int minuteOfDay) =>
      _ranges.any((r) => minuteOfDay >= r.$1 && minuteOfDay < r.$2);

  bool overlaps(TimeWindow other) {
    for (final a in _ranges) {
      for (final b in other._ranges) {
        if (a.$1 < b.$2 && b.$1 < a.$2) return true;
      }
    }
    return false;
  }

  /// Morning-ish windows (starting 4:00–15:59) get the sun, others the moon.
  bool get isDaytime => start >= 4 * 60 && start < 16 * 60;

  /// «7:00-11:00», «19:00-0:00».
  String format() => '${formatMinutes(start)}-${formatMinutes(end)}';

  static String formatMinutes(int minutes) {
    final m = minutes % minutesPerDay;
    return '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';
  }

  @override
  bool operator ==(Object other) =>
      other is TimeWindow && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TimeWindow(${format()})';
}

int minuteOfDay(DateTime time) => time.hour * 60 + time.minute;
