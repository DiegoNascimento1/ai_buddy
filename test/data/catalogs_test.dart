import 'package:ai_buddy/core/security/url_policy.dart';
import 'package:ai_buddy/data/catalogs/news_catalog.dart';
import 'package:ai_buddy/data/catalogs/tips_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('kTipCatalog', () {
    test('tem dicas, nenhuma vazia e sem duplicatas', () {
      expect(kTipCatalog, isNotEmpty);
      for (final t in kTipCatalog) {
        expect(t.category.trim(), isNotEmpty, reason: 'categoria vazia em "${t.text}"');
        expect(t.text.trim(), isNotEmpty, reason: 'texto vazio em "${t.category}"');
      }
      expect(kTipCatalog.toSet().length, kTipCatalog.length);
    });

    test('categorias distintas e ordenadas', () {
      final cats = tipCategoriesOf(kTipCatalog);
      expect(cats.toSet().length, cats.length);
      expect(cats, [...cats]..sort());
    });
  });

  group('NewsCatalog', () {
    test('temas com ids únicos e URLs do Google Notícias', () {
      final ids = NewsCatalog.topics.map((t) => t.id).toList();
      expect(ids, containsAll(['tech', 'brasil', 'fintech', 'mundo', 'economia', 'esportes']));
      expect(ids.toSet().length, ids.length);
      for (final t in NewsCatalog.topics) {
        expect(t.url, startsWith('https://news.google.com'));
      }
    });

    test('veículos com ids únicos e URLs seguras', () {
      final ids = NewsCatalog.providers.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final p in NewsCatalog.providers) {
        expect(UrlPolicy.isSafeWebUrl(p.url), isTrue, reason: p.url);
      }
    });

    test('searchUrl codifica a query', () {
      final url = NewsCatalog.searchUrl('café & cia');
      expect(url, startsWith('https://news.google.com/rss/search?q='));
      expect(url, contains('caf%C3%A9%20%26%20cia'));
      expect(url, contains('hl=pt-BR'));
    });
  });
}
