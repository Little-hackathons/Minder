import 'package:flutter_test/flutter_test.dart';
import 'package:minder/shared/widgets/linked_text.dart';

void main() {
  List<String> links(String text) =>
      linkPattern.allMatches(text).map((m) => m.group(0)!).toList();

  test('finds http(s) and www links', () {
    expect(
      links('Книга: https://books.yandex.ru/books/zpZh75JS и всё'),
      ['https://books.yandex.ru/books/zpZh75JS'],
    );
    expect(
        links('см. www.youtube.com/watch?v=1'), ['www.youtube.com/watch?v=1']);
    expect(links('http://a.ru/b?x=1&y=2'), ['http://a.ru/b?x=1&y=2']);
  });

  test('sentence punctuation is not part of the link', () {
    expect(links('Читай https://a.ru/b.'), ['https://a.ru/b']);
    expect(links('(https://a.ru/b)'), ['https://a.ru/b']);
    expect(links('https://a.ru, потом'), ['https://a.ru']);
  });

  test('plain text has no links', () {
    expect(links('Лев Толстой'), isEmpty);
  });
}
