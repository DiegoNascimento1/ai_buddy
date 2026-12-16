import 'package:xml/xml.dart';

import '../../core/security/url_policy.dart';
import '../../domain/entities/custom_feed.dart';

/// Importa/exporta listas de feeds no formato OPML 2.0.
abstract final class OpmlCodec {
  /// Lê os feeds de um OPML colado pelo usuário. Ignora entradas sem URL ou
  /// com URL fora da [UrlPolicy]. Conteúdo inválido resulta em lista vazia.
  static List<CustomFeed> decode(String opml) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(opml);
    } on XmlException {
      return const [];
    }
    final out = <CustomFeed>[];
    for (final o in doc.findAllElements('outline')) {
      final url = (o.getAttribute('xmlUrl') ?? o.getAttribute('xmlurl') ?? o.getAttribute('url'))?.trim();
      if (url == null || !UrlPolicy.isSafeWebUrl(url)) continue;
      final label = (o.getAttribute('text') ?? o.getAttribute('title') ?? Uri.tryParse(url)?.host ?? '').trim();
      out.add(CustomFeed(label.isEmpty ? 'Feed' : label, url));
    }
    return out;
  }

  static String encode(List<CustomFeed> feeds) {
    final builder = XmlBuilder()..processing('xml', 'version="1.0" encoding="UTF-8"');
    builder.element(
      'opml',
      attributes: {'version': '2.0'},
      nest: () {
        builder.element('head', nest: () => builder.element('title', nest: 'AI Buddy feeds'));
        builder.element(
          'body',
          nest: () {
            for (final f in feeds) {
              builder.element('outline', attributes: {'text': f.label, 'type': 'rss', 'xmlUrl': f.url});
            }
          },
        );
      },
    );
    return builder.buildDocument().toXmlString(pretty: true);
  }
}
