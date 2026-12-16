import 'dart:async';
import 'dart:ui' show Size;

import 'package:ai_buddy/core/time/clock.dart';
import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/news.dart';
import 'package:ai_buddy/domain/ports/clipboard_service.dart';
import 'package:ai_buddy/domain/ports/config_repository.dart';
import 'package:ai_buddy/domain/ports/link_launcher.dart';
import 'package:ai_buddy/domain/ports/news_repository.dart';
import 'package:ai_buddy/domain/ports/overlay_service.dart';
import 'package:ai_buddy/domain/ports/window_service.dart';

/// Dublês de teste dos ports. Cada um grava as chamadas para asserções.

class FixedClock implements Clock {
  FixedClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class InMemoryConfigRepository implements ConfigRepository {
  InMemoryConfigRepository([BuddyConfig? initial]) : stored = initial ?? BuddyConfig();

  BuddyConfig stored;
  int saves = 0;

  /// Simula falha de leitura (ex.: armazenamento indisponível).
  bool failLoad = false;

  @override
  Future<BuddyConfig> load() async {
    if (failLoad) throw StateError('armazenamento indisponível');
    return stored;
  }

  @override
  Future<void> save(BuddyConfig config) async {
    stored = config;
    saves++;
  }
}

/// Repositório de notícias controlado pelo teste: cada fetch fica pendente
/// até o teste completar (ou falhar) o [Completer] correspondente.
class ControlledNewsRepository implements NewsRepository {
  final Map<String, Completer<List<NewsItem>>> pending = {};
  final List<String> requested = [];

  @override
  Future<List<NewsItem>> fetch(String url) {
    requested.add(url);
    return (pending[url] = Completer<List<NewsItem>>()).future;
  }

  void complete(String url, List<NewsItem> items) => pending[url]!.complete(items);

  void fail(String url) => pending[url]!.completeError(const NewsFetchException('falhou'));
}

class RecordingWindowService implements WindowService {
  RecordingWindowService({this.isSupported = true});

  @override
  final bool isSupported;

  final List<Size> sizes = [];
  int drags = 0, minimizes = 0, quits = 0;

  @override
  Future<void> resizeAnchored(Size size) async => sizes.add(size);

  @override
  Future<void> startDragging() async => drags++;

  @override
  Future<void> minimize() async => minimizes++;

  @override
  Future<void> quit() async => quits++;
}

class FakeOverlayService implements OverlayService {
  FakeOverlayService({this.isSupported = true, this.active = false, this.grantPermission = true});

  @override
  final bool isSupported;
  bool active;
  bool grantPermission;
  bool throwOnShow = false;

  @override
  Future<bool> isActive() async => active;

  @override
  Future<bool> show() async {
    if (throwOnShow) throw Exception('plataforma indisponível');
    active = grantPermission;
    return active;
  }

  @override
  Future<void> close() async => active = false;
}

class RecordingLinkLauncher implements LinkLauncher {
  final List<String> opened = [];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

class RecordingClipboard implements ClipboardService {
  final List<String> copies = [];

  String? get last => copies.isEmpty ? null : copies.last;

  @override
  Future<void> copy(String text) async => copies.add(text);
}
