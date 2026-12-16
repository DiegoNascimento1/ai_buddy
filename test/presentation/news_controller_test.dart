import 'package:ai_buddy/data/catalogs/news_catalog.dart';
import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/custom_feed.dart';
import 'package:ai_buddy/domain/entities/news.dart';
import 'package:ai_buddy/presentation/controllers/config_controller.dart';
import 'package:ai_buddy/presentation/controllers/news_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fakes.dart';

void main() {
  late ConfigController config;
  late ControlledNewsRepository repo;
  late RecordingLinkLauncher links;
  late NewsController news;

  setUp(() async {
    config = ConfigController(
      InMemoryConfigRepository(
        BuddyConfig(
          disabledTabs: {
            for (final t in NewsCatalog.topics)
              if (t.id != 'tech' && t.id != 'saude') t.id,
          },
          customFeeds: [const CustomFeed('Meu', 'https://meu.com/rss')],
        ),
      ),
    );
    await config.load();
    repo = ControlledNewsRepository();
    links = RecordingLinkLauncher();
    news = NewsController(config: config, repository: repo, links: links);
  });

  tearDown(() => news.dispose());

  NewsSource source(String id) => news.sources.firstWhere((s) => s.id == id);

  test('carregamento que termina depois do dispose não avisa nem altera estado', () async {
    final tech = source('tech');
    final pending = news.select(tech);
    news.dispose();
    repo.complete(tech.url, const [NewsItem(title: 'x', link: 'https://a.com')]);
    await pending; // não lança "used after being disposed"
    expect(news.items, isEmpty);
    news = NewsController(config: config, repository: repo, links: links); // para o tearDown
  });

  test('abas = temas ligados + veículos ligados + feeds próprios', () {
    expect(news.sources.map((s) => s.id), ['tech', 'saude', 'custom:https://meu.com/rss']);
  });

  test('resposta lenta de outra aba não sobrescreve a aba atual', () async {
    final slow = news.select(source('tech'));
    final fast = news.select(source('saude'));
    final saudeUrl = source('saude').url;
    final techUrl = source('tech').url;

    repo.complete(saudeUrl, const [NewsItem(title: 'saúde', link: 'https://s.com')]);
    await fast;
    repo.complete(techUrl, const [NewsItem(title: 'tech antiga', link: 'https://t.com')]);
    await slow;

    expect(news.activeSourceId, 'saude');
    expect(news.items.single.title, 'saúde');
    expect(news.loading, isFalse);
  });

  test('falha mostra mensagem e limpa a lista', () async {
    final f = news.select(source('tech'));
    repo.fail(source('tech').url);
    await f;
    expect(news.error, NewsController.loadErrorMessage);
    expect(news.items, isEmpty);
  });

  test('busca cria a aba de tema e consulta o Google Notícias', () async {
    final f = news.search('  pix  ');
    expect(news.sources.first.label, '🔎 pix');
    expect(repo.requested.last, NewsCatalog.searchUrl('pix'));
    repo.complete(repo.requested.last, const []);
    await f;
    expect(news.activeSourceId, NewsCatalog.searchSourceId);
  });

  test('abrir notícia abre o link e aprende o interesse do tema', () async {
    final f = news.select(source('saude'));
    repo.complete(source('saude').url, const []);
    await f;
    await news.openItem(const NewsItem(title: 't', link: 'https://s.com/1'));
    expect(links.opened, ['https://s.com/1']);
    expect(config.config.interest['Saúde'], 0.5);
  });

  test('se a aba ativa for desligada, troca para a primeira disponível', () async {
    final f = news.select(source('saude'));
    repo.complete(source('saude').url, const []);
    await f;
    config.update((c) => c.copyWith(disabledTabs: {...c.disabledTabs, 'saude'}));
    expect(news.activeSourceId, 'tech');
  });
}
