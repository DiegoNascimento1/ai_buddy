/// Uma notícia lida de um feed RSS/Atom.
class NewsItem {
  const NewsItem({required this.title, required this.link, this.source = '', this.date});

  final String title;
  final String link;
  final String source;

  /// Data de publicação em UTC (ou `null` se o feed não informar/for inválida).
  final DateTime? date;
}

/// Uma fonte de notícias exibida como aba: tema, veículo ou feed do usuário.
class NewsSource {
  const NewsSource(this.id, this.label, this.url);

  final String id;
  final String label;
  final String url;

  @override
  bool operator ==(Object other) => other is NewsSource && other.id == id && other.label == label && other.url == url;

  @override
  int get hashCode => Object.hash(id, label, url);
}
