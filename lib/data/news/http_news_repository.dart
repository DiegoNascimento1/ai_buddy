import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/security/url_policy.dart';
import '../../domain/entities/news.dart';
import '../../domain/ports/news_repository.dart';
import 'feed_parser.dart';

/// Busca feeds via HTTP.
///
/// Proteções:
/// - só busca URLs aceitas pela [UrlPolicy];
/// - limita o tamanho da resposta ([maxBytes]) e o tempo total ([timeout]);
///   estourado o prazo, a leitura do corpo é interrompida (a conexão não fica
///   baixando em segundo plano);
/// - decodifica como UTF-8 quando o servidor não informa o charset (o padrão
///   do pacote `http` seria latin1, o que quebra acentos).
class HttpNewsRepository implements NewsRepository {
  HttpNewsRepository({
    http.Client? client,
    this.parser = const FeedParser(),
    this.corsProxyPrefix,
    this.timeout = const Duration(seconds: 12),
    this.maxBytes = 5 * 1024 * 1024,
    this.userAgent = defaultUserAgent,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final FeedParser parser;

  /// Prefixo de proxy CORS (só na web). A URL do feed é anexada codificada.
  final String? corsProxyPrefix;

  final Duration timeout;
  final int maxBytes;

  /// `User-Agent` enviado (só no nativo). Na web deve ser `null`: o navegador
  /// controla esse cabeçalho e defini-lo força um preflight CORS.
  final String? userAgent;

  static const defaultUserAgent = 'AIBuddy/1.0 (+RSS reader)';

  @override
  Future<List<NewsItem>> fetch(String url) async {
    if (!UrlPolicy.isSafeWebUrl(url)) {
      throw const NewsFetchException('URL de feed recusada');
    }
    final proxy = corsProxyPrefix;
    final target = proxy == null ? url : '$proxy${Uri.encodeComponent(url)}';
    final String body;
    final clock = Stopwatch()..start();
    try {
      body = await _download(Uri.parse(target), clock).timeout(timeout);
    } on NewsFetchException {
      rethrow;
    } on TimeoutException {
      throw const NewsFetchException('tempo esgotado');
    } on Exception catch (e) {
      throw NewsFetchException('falha de rede: $e');
    }
    return parser.parse(body);
  }

  Future<String> _download(Uri uri, Stopwatch clock) async {
    final request = http.Request('GET', uri);
    final ua = userAgent;
    if (ua != null) request.headers['User-Agent'] = ua;
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      throw NewsFetchException('HTTP ${response.statusCode}');
    }
    final declared = response.contentLength;
    if (declared != null && declared > maxBytes) {
      throw const NewsFetchException('feed grande demais');
    }
    final bytes = BytesBuilder(copy: false);
    // Sair do `await for` cancela a assinatura e fecha a conexão.
    await for (final chunk in response.stream) {
      if (clock.elapsed > timeout) throw TimeoutException('leitura do feed', timeout);
      bytes.add(chunk);
      if (bytes.length > maxBytes) {
        throw const NewsFetchException('feed grande demais');
      }
    }
    return decodeBody(bytes.takeBytes(), response.headers['content-type']);
  }

  /// Decodifica o corpo respeitando o charset do `Content-Type`; sem charset
  /// (ou charset desconhecido), usa UTF-8 tolerante.
  static String decodeBody(List<int> bytes, String? contentType) {
    String? charset;
    if (contentType != null) {
      try {
        charset = MediaType.parse(contentType).parameters['charset'];
      } on FormatException {
        charset = null;
      }
    }
    final encoding = charset == null ? null : Encoding.getByName(charset);
    if (encoding == null || encoding == utf8) {
      return utf8.decode(bytes, allowMalformed: true);
    }
    return encoding.decode(bytes);
  }

  void close() => _client.close();
}
