/// Perfil de interesse do usuário: um score por categoria de dica, aprendido
/// com 👍/👎 nos balões, com as notícias abertas e com o onboarding.
///
/// Funções puras: recebem o mapa atual e devolvem um novo mapa.
abstract final class InterestProfile {
  static const minScore = -5.0;
  static const maxScore = 10.0;
  static const likeDelta = 2.0;
  static const dislikeDelta = -1.5;
  static const newsOpenedDelta = 0.5;
  static const onboardingScore = 3.0;

  /// Peso mínimo no sorteio: toda categoria ainda aparece de vez em quando.
  static const minWeight = 0.25;

  /// Tema de notícia -> categorias de dica relacionadas (sinal implícito).
  static const Map<String, List<String>> newsTopicToCategories = {
    'tech': ['AI Code', 'Git', 'Debug', 'VS Code', 'Terminal'],
    'fintech': ['PIX', 'Reconciliação', 'API'],
    'economia': ['PIX', 'API', 'Reconciliação'],
    'ciencia': ['Foco', 'Mentalidade'],
    'saude': ['Saúde', 'Pausa'],
  };

  /// Peso de uma categoria no sorteio: `1 + score`, com piso [minWeight].
  static double weightOf(Map<String, double> interest, String category) {
    final w = 1.0 + (interest[category] ?? 0);
    return w < minWeight ? minWeight : w;
  }

  static Map<String, double> bump(Map<String, double> interest, String category, double delta) => {
    ...interest,
    category: ((interest[category] ?? 0) + delta).clamp(minScore, maxScore),
  };

  /// 👍 / 👎 numa dica da [category].
  static Map<String, double> rate(Map<String, double> interest, String category, {required bool liked}) =>
      bump(interest, category, liked ? likeDelta : dislikeDelta);

  /// Abrir uma notícia do tema [topicId] reforça as categorias relacionadas.
  static Map<String, double> learnFromNewsTopic(Map<String, double> interest, String topicId) {
    final categories = newsTopicToCategories[topicId];
    if (categories == null) return interest;
    var out = interest;
    for (final c in categories) {
      out = bump(out, c, newsOpenedDelta);
    }
    return out;
  }

  /// Semeia o perfil com os interesses escolhidos no onboarding.
  static Map<String, double> seed(Map<String, double> interest, Iterable<String> categories) => {
    ...interest,
    for (final c in categories) c: onboardingScore,
  };

  /// Categorias mais relevantes (|score| > 0.05), da maior para a menor.
  static List<MapEntry<String, double>> ranking(Map<String, double> interest, {int limit = 6}) {
    final ranked = interest.entries.where((e) => e.value.abs() > 0.05).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ranked.take(limit).toList();
  }
}
