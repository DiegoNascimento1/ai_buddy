import '../entities/news.dart';

/// Busca as notícias de um feed.
abstract interface class NewsRepository {
  /// Lança [NewsFetchException] se a URL for recusada, a rede falhar ou o
  /// conteúdo não for um feed válido.
  Future<List<NewsItem>> fetch(String url);
}

/// Falha ao obter ou interpretar um feed.
class NewsFetchException implements Exception {
  const NewsFetchException(this.message);

  final String message;

  @override
  String toString() => 'NewsFetchException: $message';
}
