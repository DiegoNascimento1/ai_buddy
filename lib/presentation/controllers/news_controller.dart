import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/catalogs/news_catalog.dart';
import '../../domain/entities/news.dart';
import '../../domain/ports/link_launcher.dart';
import '../../domain/ports/news_repository.dart';
import '../../domain/services/interest_profile.dart';
import 'config_controller.dart';
import 'dispose_safe_notifier.dart';

/// Abas de notícias, carregamento dos feeds, busca por tema e abertura de links.
class NewsController extends ChangeNotifier with DisposeSafeNotifier {
  NewsController({required this._config, required this._repository, required this._links}) {
    _config.addListener(_ensureValidActiveSource);
  }

  final ConfigController _config;
  final NewsRepository _repository;
  final LinkLauncher _links;

  static const loadErrorMessage = 'Não consegui carregar agora. Verifique a conexão e tente de novo.';

  String? _searchQuery;
  String _activeSourceId = 'tech';
  bool _loading = false;
  String? _error;
  List<NewsItem> _items = const [];

  /// Cada carregamento recebe um número; só o mais recente pode publicar o
  /// resultado (evita que uma resposta lenta de outra aba sobrescreva a atual).
  int _generation = 0;

  bool get loading => _loading;
  String? get error => _error;
  List<NewsItem> get items => _items;
  String get activeSourceId => _activeSourceId;

  /// Abas visíveis: busca ativa + temas ligados + veículos ligados + feeds próprios.
  List<NewsSource> get sources {
    final cfg = _config.config;
    final query = _searchQuery;
    return [
      if (query != null && query.isNotEmpty)
        NewsSource(NewsCatalog.searchSourceId, '🔎 $query', NewsCatalog.searchUrl(query)),
      for (final t in NewsCatalog.topics)
        if (!cfg.disabledTabs.contains(t.id)) t,
      for (final p in NewsCatalog.providers)
        if (cfg.enabledProviders.contains(p.id)) p,
      for (final f in cfg.customFeeds) NewsSource(f.sourceId, f.label, f.url),
    ];
  }

  /// Carrega a aba ativa (ao abrir o painel).
  Future<void> refresh() async {
    final all = sources;
    if (all.isEmpty) return;
    final active = all.firstWhere((s) => s.id == _activeSourceId, orElse: () => all.first);
    await select(active);
  }

  Future<void> select(NewsSource source) async {
    _activeSourceId = source.id;
    final generation = ++_generation;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _repository.fetch(source.url);
      if (generation != _generation) return;
      _items = items;
    } on Exception {
      if (generation != _generation) return;
      _items = const [];
      _error = loadErrorMessage;
    } finally {
      if (generation == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    _searchQuery = q;
    await select(NewsSource(NewsCatalog.searchSourceId, '🔎 $q', NewsCatalog.searchUrl(q)));
  }

  /// Abre a notícia no navegador e usa o tema da aba como sinal de interesse.
  Future<bool> openItem(NewsItem item) {
    final topic = _activeSourceId;
    _config.update((c) => c.copyWith(interest: InterestProfile.learnFromNewsTopic(c.interest, topic)));
    return _links.open(item.link);
  }

  void _ensureValidActiveSource() {
    final all = sources;
    if (all.isEmpty || all.any((s) => s.id == _activeSourceId)) return;
    _activeSourceId = all.first.id;
    notifyListeners();
  }

  @override
  void dispose() {
    _config.removeListener(_ensureValidActiveSource);
    _generation++; // descarta qualquer carregamento ainda em andamento
    super.dispose();
  }
}
