import 'dart:async';
import 'dart:convert';

import 'package:ai_buddy/data/news/http_news_repository.dart';
import 'package:ai_buddy/domain/ports/news_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _rss = '<rss><channel><item><title>Notícia é boa</title><link>https://a.com</link></item></channel></rss>';

void main() {
  group('HttpNewsRepository.fetch', () {
    test('UTF-8 sem charset no Content-Type preserva acentos', () async {
      final repo = HttpNewsRepository(
        client: MockClient(
          (_) async => http.Response.bytes(utf8.encode(_rss), 200, headers: {'content-type': 'application/rss+xml'}),
        ),
      );
      final items = await repo.fetch('https://feed.com/rss');
      expect(items.single.title, 'Notícia é boa');
    });

    test('respeita charset explícito (latin1)', () async {
      final repo = HttpNewsRepository(
        client: MockClient(
          (_) async =>
              http.Response.bytes(latin1.encode(_rss), 200, headers: {'content-type': 'text/xml; charset=iso-8859-1'}),
        ),
      );
      expect((await repo.fetch('https://feed.com/rss')).single.title, 'Notícia é boa');
    });

    test('recusa URL fora da política sem fazer requisição', () async {
      var calls = 0;
      final repo = HttpNewsRepository(
        client: MockClient((_) async {
          calls++;
          return http.Response(_rss, 200);
        }),
      );
      await expectLater(repo.fetch('file:///etc/passwd'), throwsA(isA<NewsFetchException>()));
      expect(calls, 0);
    });

    test('status diferente de 200 vira NewsFetchException', () async {
      final repo = HttpNewsRepository(client: MockClient((_) async => http.Response('', 503)));
      await expectLater(repo.fetch('https://feed.com/rss'), throwsA(isA<NewsFetchException>()));
    });

    test('resposta maior que o limite é recusada', () async {
      final repo = HttpNewsRepository(maxBytes: 100, client: MockClient((_) async => http.Response('x' * 500, 200)));
      await expectLater(repo.fetch('https://feed.com/rss'), throwsA(isA<NewsFetchException>()));
    });

    test('falha de rede vira NewsFetchException', () async {
      final repo = HttpNewsRepository(client: MockClient((_) async => throw http.ClientException('offline')));
      await expectLater(repo.fetch('https://feed.com/rss'), throwsA(isA<NewsFetchException>()));
    });

    test('timeout vira NewsFetchException', () async {
      final repo = HttpNewsRepository(
        timeout: const Duration(milliseconds: 10),
        client: MockClient((_) => Completer<http.Response>().future),
      );
      await expectLater(repo.fetch('https://feed.com/rss'), throwsA(isA<NewsFetchException>()));
    });

    test('estourado o prazo, para de ler o corpo (cancela o stream)', () async {
      final cancelled = Completer<void>();
      late final StreamController<List<int>> body;
      body = StreamController<List<int>>(onCancel: cancelled.complete);
      addTearDown(body.close);
      // Corpo "gotejando": um pedaço a cada 20 ms, indefinidamente.
      final drip = Timer.periodic(const Duration(milliseconds: 20), (_) => body.add([0x20]));
      addTearDown(drip.cancel);
      final repo = HttpNewsRepository(
        timeout: const Duration(milliseconds: 60),
        client: MockClient.streaming((_, _) async => http.StreamedResponse(body.stream, 200)),
      );
      await expectLater(repo.fetch('https://feed.com/rss'), throwsA(isA<NewsFetchException>()));
      await cancelled.future.timeout(const Duration(seconds: 2));
    });

    test('com proxy, a URL do feed vai codificada no prefixo', () async {
      Uri? requested;
      final repo = HttpNewsRepository(
        corsProxyPrefix: 'https://proxy.dev/raw?url=',
        client: MockClient((req) async {
          requested = req.url;
          return http.Response(_rss, 200);
        }),
      );
      await repo.fetch('https://feed.com/rss?a=1&b=2');
      expect(requested.toString(), 'https://proxy.dev/raw?url=https%3A%2F%2Ffeed.com%2Frss%3Fa%3D1%26b%3D2');
    });
  });

  test('User-Agent só é enviado quando configurado (nativo)', () async {
    final seen = <String?>[];
    http.Client client() => MockClient((req) async {
      seen.add(req.headers['User-Agent']);
      return http.Response(_rss, 200);
    });
    await HttpNewsRepository(client: client()).fetch('https://feed.com/rss');
    await HttpNewsRepository(client: client(), userAgent: null).fetch('https://feed.com/rss');
    expect(seen, [HttpNewsRepository.defaultUserAgent, null]);
  });

  test('decodeBody: charset desconhecido cai para UTF-8', () {
    expect(HttpNewsRepository.decodeBody(utf8.encode('ação'), 'text/xml; charset=x-desconhecido'), 'ação');
    expect(HttpNewsRepository.decodeBody(utf8.encode('ação'), 'isso não é content-type'), 'ação');
  });
}
