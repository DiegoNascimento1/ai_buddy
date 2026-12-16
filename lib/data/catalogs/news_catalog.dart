import '../../domain/entities/news.dart';

/// Fontes de notícia embutidas no app.
abstract final class NewsCatalog {
  static const _locale = 'hl=pt-BR&gl=BR&ceid=BR:pt-419';

  /// Temas (seções do Google Notícias em pt-BR — sem chave de API).
  /// Ligados por padrão; o usuário desliga nas Configurações.
  static final List<NewsSource> topics = [
    NewsSource('tech', 'Tecnologia', sectionUrl('TECHNOLOGY')),
    const NewsSource('brasil', 'Brasil', 'https://news.google.com/rss?$_locale'),
    NewsSource('mundo', 'Mundo', sectionUrl('WORLD')),
    NewsSource('economia', 'Economia', sectionUrl('BUSINESS')),
    NewsSource('esportes', 'Esportes', sectionUrl('SPORTS')),
    NewsSource('ciencia', 'Ciência', sectionUrl('SCIENCE')),
    NewsSource('saude', 'Saúde', sectionUrl('HEALTH')),
    NewsSource('entreter', 'Entretenimento', sectionUrl('ENTERTAINMENT')),
    NewsSource('fintech', 'Fintech', searchUrl('fintech OR "mercado financeiro" OR pix OR "banco central"')),
  ];

  /// Veículos (RSS oficial de cada um). Desligados por padrão.
  static const List<NewsSource> providers = [
    NewsSource('g1', 'G1', 'https://g1.globo.com/rss/g1/'),
    NewsSource('uol', 'UOL', 'https://rss.uol.com.br/feed/noticias.xml'),
    NewsSource('folha', 'Folha', 'https://feeds.folha.uol.com.br/emcimadahora/rss091.xml'),
    NewsSource('cnn', 'CNN Brasil', 'https://www.cnnbrasil.com.br/feed/'),
    NewsSource('bbc', 'BBC Brasil', 'https://feeds.bbci.co.uk/portuguese/rss.xml'),
    NewsSource('infomoney', 'InfoMoney', 'https://www.infomoney.com.br/feed/'),
    NewsSource('exame', 'Exame', 'https://exame.com/feed/'),
    NewsSource('tecnoblog', 'Tecnoblog', 'https://tecnoblog.net/feed/'),
    NewsSource('canaltech', 'Canaltech', 'https://canaltech.com.br/rss/'),
    NewsSource('olhardigital', 'Olhar Digital', 'https://olhardigital.com.br/feed/'),
  ];

  /// Id da aba de busca livre.
  static const searchSourceId = 'topic';

  /// URL de uma seção de tópico do Google Notícias.
  static String sectionUrl(String topic) => 'https://news.google.com/rss/headlines/section/topic/$topic?$_locale';

  /// URL de busca por tema livre (a query é codificada).
  static String searchUrl(String query) =>
      'https://news.google.com/rss/search?q=${Uri.encodeComponent(query)}&$_locale';
}
