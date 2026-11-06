/// Splits a duration written at the end of an item title in brackets, the
/// way the pre-redesign lists stored it: «Позавтракать (20 мин.)»,
/// «Принять таблы (30 сек.)», «Тренировка (1 ч. 30 мин.)».
///
/// Returns the title without the brackets and the duration in seconds, or
/// null when the end of the title is not exactly such a duration (anything
/// else in the brackets, like «до 20 мин.», leaves the item alone).
({String title, int seconds})? splitTitleDuration(String raw) {
  final match = _tail.firstMatch(raw);
  if (match == null) return null;
  final title = match.group(1)!.trim();
  final inside = match.group(2)!;
  if (title.isEmpty) return null;

  var rest = inside.trim();
  var seconds = 0;
  var parts = 0;
  while (rest.isNotEmpty) {
    final part = _part.firstMatch(rest);
    if (part == null) return null;
    final value = int.parse(part.group(1)!);
    final unit = part.group(2)!.toLowerCase();
    seconds += value * _unitSeconds(unit);
    parts++;
    rest = rest.substring(part.end).trimLeft();
  }
  if (parts == 0 || seconds <= 0) return null;
  return (title: title, seconds: seconds);
}

final _tail = RegExp(r'^(.*?)\s*\(([^()]+)\)\s*$');

final _part = RegExp(
  r'^(\d+)\s*(часов|часа|час|ч|минуты|минута|минут|мин|секунды|секунда|секунд|сек)\.?(?=\s|,|$),?',
  caseSensitive: false,
);

int _unitSeconds(String unit) {
  if (unit.startsWith('ч')) return 3600;
  if (unit.startsWith('м')) return 60;
  return 1;
}
