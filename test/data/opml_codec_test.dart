import 'package:ai_buddy/data/news/opml_codec.dart';
import 'package:ai_buddy/domain/entities/custom_feed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OpmlCodec.decode', () {
    test('extrai feeds e ignora outline sem url', () {
      const opml =
          '<opml version="2.0"><body>'
          '<outline text="Tec" xmlUrl="https://a.com/rss"/>'
          '<outline title="B" xmlUrl="https://b.com/feed"/>'
          '<outline text="sem url"/>'
          '<outline xmlUrl="https://c.com/x"/>'
          '</body></opml>';
      expect(OpmlCodec.decode(opml), const [
        CustomFeed('Tec', 'https://a.com/rss'),
        CustomFeed('B', 'https://b.com/feed'),
        CustomFeed('c.com', 'https://c.com/x'),
      ]);
    });

    test('recusa URLs fora da política (file:, javascript:)', () {
      const opml =
          '<opml><body>'
          '<outline text="local" xmlUrl="file:///etc/passwd"/>'
          '<outline text="js" xmlUrl="javascript:alert(1)"/>'
          '<outline text="ok" xmlUrl="https://ok.com/rss"/>'
          '</body></opml>';
      expect(OpmlCodec.decode(opml), const [CustomFeed('ok', 'https://ok.com/rss')]);
    });

    test('conteúdo inválido retorna vazio', () {
      expect(OpmlCodec.decode('não é xml'), isEmpty);
    });
  });

  test('encode + decode fazem round-trip (inclui & e aspas)', () {
    const feeds = [CustomFeed('G1', 'https://g1.com/rss'), CustomFeed('Tec & "Cia"', 'https://t.com/feed?a=1&b=2')];
    expect(OpmlCodec.decode(OpmlCodec.encode(feeds)), feeds);
  });
}
