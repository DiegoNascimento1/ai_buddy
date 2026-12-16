import 'package:xml/xml.dart';

import '../../domain/entities/news.dart';
import '../../domain/ports/news_repository.dart';
import 'feed_date_parser.dart';

/// Converte o XML de um feed RSS 2.0 ou Atom em [NewsItem]s.
class FeedParser {
  const FeedParser({this.maxItems = 18});

  final int maxItems;

  /// Lança [NewsFetchException] se o conteúdo não for XML válido.
  List<NewsItem> parse(String xml) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(xml);
    } on XmlException catch (e) {
      throw NewsFetchException('feed inválido: ${e.message}');
    }
    // RSS 2.0 usa <item>; Atom usa <entry>.
    var entries = doc.findAllElements('item');
    if (entries.isEmpty) entries = doc.findAllElements('entry');

    return [for (final it in entries.take(maxItems)) _toItem(it)];
  }

  NewsItem _toItem(XmlElement it) {
    String tag(String name) => it.getElement(name)?.innerText.trim() ?? '';

    final title = tag('title');
    // link: no RSS é o texto de <link>; no Atom é o atributo href.
    var link = tag('link');
    if (link.isEmpty) link = _atomLink(it);
    // data: RSS = pubDate; Atom = published/updated.
    final dateText = [
      tag('pubDate'),
      tag('published'),
      tag('updated'),
    ].firstWhere((s) => s.isNotEmpty, orElse: () => '');

    return NewsItem(
      title: title.isEmpty ? '(sem título)' : title,
      link: link,
      source: tag('source'),
      date: FeedDateParser.parse(dateText),
    );
  }

  /// No Atom, o link do artigo é o `rel="alternate"` (ou sem `rel`). Os outros
  /// (`replies`, `edit`, `self`...) apontam para comentários ou APIs.
  static String _atomLink(XmlElement entry) {
    for (final l in entry.findElements('link')) {
      final rel = l.getAttribute('rel');
      final href = l.getAttribute('href')?.trim() ?? '';
      if (href.isNotEmpty && (rel == null || rel == 'alternate')) return href;
    }
    return '';
  }
}
