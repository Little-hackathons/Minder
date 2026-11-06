import 'package:flutter_test/flutter_test.dart';
import 'package:minder/core/logic/title_duration.dart';

void main() {
  test('splits a plain duration from the end of a title', () {
    expect(splitTitleDuration('Позавтракать (20 мин.)'),
        (title: 'Позавтракать', seconds: 1200));
    expect(splitTitleDuration('Принять таблы (30 сек.)'),
        (title: 'Принять таблы', seconds: 30));
    expect(splitTitleDuration('Подготовить чайник на утро (2 мин.)'),
        (title: 'Подготовить чайник на утро', seconds: 120));
    expect(splitTitleDuration('Тренировка (1 ч. 30 мин.)'),
        (title: 'Тренировка', seconds: 5400));
    expect(
        splitTitleDuration('Сон (8 часов)'), (title: 'Сон', seconds: 8 * 3600));
    expect(splitTitleDuration('ЛФК с валиками (30 мин)'),
        (title: 'ЛФК с валиками', seconds: 1800));
  });

  test('leaves anything else alone', () {
    expect(splitTitleDuration('Мыть посуду (до 20 мин.)'), isNull);
    expect(splitTitleDuration('Выпить воды'), isNull);
    expect(splitTitleDuration('Купить (молоко)'), isNull);
    expect(splitTitleDuration('(5 мин.)'), isNull);
    expect(splitTitleDuration('Зарядка (5 мин.) утром'), isNull);
    expect(splitTitleDuration('Зарядка (0 мин.)'), isNull);
    expect(splitTitleDuration('Минуты (5 минимум)'), isNull);
  });
}
