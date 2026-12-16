import 'package:ai_buddy/data/news/feed_date_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedDateParser.parse', () {
    test('ISO-8601 (Atom) vira UTC', () {
      expect(FeedDateParser.parse('2026-06-18T10:00:00-03:00'), DateTime.utc(2026, 6, 18, 13));
      expect(FeedDateParser.parse('2026-06-18T10:00:00Z'), DateTime.utc(2026, 6, 18, 10));
    });

    test('RFC-822 com dia da semana e GMT', () {
      expect(FeedDateParser.parse('Thu, 18 Jun 2026 10:00:00 GMT'), DateTime.utc(2026, 6, 18, 10));
    });

    test('RFC-822 respeita fuso numérico', () {
      expect(FeedDateParser.parse('Thu, 18 Jun 2026 10:00:00 -0300'), DateTime.utc(2026, 6, 18, 13));
      expect(FeedDateParser.parse('18 Jun 2026 10:00:00 +0530'), DateTime.utc(2026, 6, 18, 4, 30));
    });

    test('RFC-822 sem dia da semana, sem segundos, ano curto e fuso nomeado', () {
      expect(FeedDateParser.parse('18 Jun 2026 10:00 GMT'), DateTime.utc(2026, 6, 18, 10));
      expect(FeedDateParser.parse('Thu, 18 Jun 26 10:00:00 EST'), DateTime.utc(2026, 6, 18, 15));
    });

    test('valores inválidos viram null', () {
      expect(FeedDateParser.parse(''), isNull);
      expect(FeedDateParser.parse('ontem à tarde'), isNull);
      expect(FeedDateParser.parse('18 Foo 2026 10:00:00 GMT'), isNull);
      expect(FeedDateParser.parse('18 Jun 2026 10:00:00 XYZ'), isNull);
    });
  });
}
