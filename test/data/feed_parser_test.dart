import 'package:ai_buddy/data/news/feed_parser.dart';
import 'package:ai_buddy/domain/ports/news_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = FeedParser(maxItems: 2);

  test('lê RSS 2.0', () {
    const rss =
        '<rss><channel>'
        '<item><title>Notícia A</title><link>https://a.com/1</link>'
        '<pubDate>Thu, 18 Jun 2026 10:00:00 GMT</pubDate><source>Fonte A</source></item>'
        '<item><title></title><link>https://a.com/2</link></item>'
        '<item><title>Excedente</title></item>'
        '</channel></rss>';
    final items = parser.parse(rss);
    expect(items, hasLength(2)); // respeita maxItems
    expect(items[0].title, 'Notícia A');
    expect(items[0].link, 'https://a.com/1');
    expect(items[0].source, 'Fonte A');
    expect(items[0].date, DateTime.utc(2026, 6, 18, 10));
    expect(items[1].title, '(sem título)');
    expect(items[1].date, isNull);
  });

  test('lê Atom (link no atributo href)', () {
    const atom =
        '<feed xmlns="http://www.w3.org/2005/Atom">'
        '<entry><title>Post</title><link href="https://b.com/p"/>'
        '<updated>2026-06-18T10:00:00Z</updated></entry></feed>';
    final items = parser.parse(atom);
    expect(items.single.link, 'https://b.com/p');
    expect(items.single.date, DateTime.utc(2026, 6, 18, 10));
  });

  test('Atom: usa o link rel="alternate" mesmo se vier depois de outros', () {
    const atom =
        '<feed xmlns="http://www.w3.org/2005/Atom"><entry><title>Post</title>'
        '<link rel="replies" href="https://blog.com/feeds/1/comments"/>'
        '<link rel="edit" href="https://blog.com/api/1"/>'
        '<link rel="alternate" href="https://blog.com/post-1"/>'
        '</entry><entry><title>Sem rel</title>'
        '<link rel="self" href="https://blog.com/api/2"/><link href="https://blog.com/post-2"/>'
        '</entry></feed>';
    final items = parser.parse(atom);
    expect(items.map((i) => i.link), ['https://blog.com/post-1', 'https://blog.com/post-2']);
  });

  test('XML inválido lança NewsFetchException', () {
    expect(() => parser.parse('<rss><item>'), throwsA(isA<NewsFetchException>()));
  });

  test('não expande entidades declaradas no DOCTYPE (XXE / billion laughs)', () {
    const xml =
        '<?xml version="1.0"?><!DOCTYPE rss [<!ENTITY boom "EXPANDIDO">'
        '<!ENTITY ext SYSTEM "file:///etc/hostname">]>'
        '<rss><channel><item><title>&boom;&ext;</title></item></channel></rss>';
    try {
      final title = parser.parse(xml).single.title;
      expect(title, isNot(contains('EXPANDIDO')));
    } on NewsFetchException {
      // Recusar o documento também é aceitável.
    }
  });
}
