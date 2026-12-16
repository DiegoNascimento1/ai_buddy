import 'package:ai_buddy/core/security/url_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UrlPolicy.isSafeWebUrl', () {
    test('aceita http e https com host', () {
      expect(UrlPolicy.isSafeWebUrl('https://g1.globo.com/rss/g1/'), isTrue);
      expect(UrlPolicy.isSafeWebUrl('http://exemplo.com/feed'), isTrue);
      expect(UrlPolicy.isSafeWebUrl('  HTTPS://Exemplo.com  '), isTrue);
    });

    test('recusa esquemas perigosos ou sem host', () {
      for (final url in [
        'file:///etc/passwd',
        'javascript:alert(1)',
        'data:text/html,<script>',
        'ms-msdt:/id PCWDiagnostic',
        'search-ms:query=x',
        'ftp://exemplo.com/a',
        'https://',
        '/relativo',
        '',
        'não é url',
      ]) {
        expect(UrlPolicy.isSafeWebUrl(url), isFalse, reason: url);
      }
    });
  });
}
