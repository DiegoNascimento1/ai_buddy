// Teste de arquitetura: garante a regra de dependência entre camadas descrita
// no ARCHITECTURE.md §3. Se este teste falhar, a mudança importou algo de uma
// camada que ela não deveria conhecer.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _importRe = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);

/// Camada de um arquivo em lib/ (primeiro diretório), ou `main` para lib/main.dart.
String _layerOf(String libRelativePath) {
  final parts = libRelativePath.split('/');
  return parts.length == 1 ? 'main' : parts.first;
}

/// Resolve um import relativo/`package:ai_buddy` para um caminho relativo a lib/.
String? _resolve(String fromLibPath, String uri) {
  if (uri.startsWith('package:ai_buddy/')) return uri.substring('package:ai_buddy/'.length);
  if (uri.contains(':')) return null; // dart:, package: de terceiros
  final base = Uri.parse('file:///lib/$fromLibPath');
  final resolved = base.resolve(uri).path; // /lib/...
  return resolved.startsWith('/lib/') ? resolved.substring('/lib/'.length) : null;
}

Map<String, List<String>> _imports() {
  final result = <String, List<String>>{};
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final rel = entity.path.replaceAll(r'\', '/').substring('lib/'.length);
    result[rel] = [for (final m in _importRe.allMatches(entity.readAsStringSync())) m.group(1)!];
  }
  return result;
}

void main() {
  final imports = _imports();

  test('encontra os arquivos de lib/', () => expect(imports.keys, contains('main.dart')));

  // Camadas internas que cada camada pode importar.
  const allowed = <String, Set<String>>{
    'core': {'core'},
    'domain': {'domain', 'core'},
    'data': {'data', 'domain', 'core'},
    'infrastructure': {'infrastructure', 'domain', 'core'},
    'presentation': {'presentation', 'domain', 'core', 'data'},
    'app': {'app', 'presentation', 'domain', 'core', 'data', 'infrastructure'},
    'main': {'app', 'presentation', 'domain', 'core', 'data', 'infrastructure'},
  };

  test('cada camada só importa as camadas permitidas', () {
    final violations = <String>[];
    imports.forEach((file, uris) {
      final layer = _layerOf(file);
      for (final uri in uris) {
        final target = _resolve(file, uri);
        if (target == null) continue;
        final targetLayer = _layerOf(target);
        if (!(allowed[layer]?.contains(targetLayer) ?? false)) {
          violations.add('$file -> $uri ($layer não pode depender de $targetLayer)');
        }
      }
    });
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('presentation só usa de data/ catálogos e codecs puros (sem I/O)', () {
    final violations = <String>[];
    imports.forEach((file, uris) {
      if (_layerOf(file) != 'presentation') return;
      for (final uri in uris) {
        final target = _resolve(file, uri);
        if (target == null || !target.startsWith('data/')) continue;
        final pure = target.startsWith('data/catalogs/') || target == 'data/news/opml_codec.dart';
        if (!pure) violations.add('$file -> $uri');
      }
    });
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('domain e core não dependem de widgets do Flutter nem de pacotes de I/O', () {
    const forbidden = [
      'package:flutter/material.dart',
      'package:material_ui/',
      'package:cupertino_ui/',
      'package:flutter/widgets.dart',
      'package:flutter/services.dart',
      'package:http/',
      'package:shared_preferences/',
      'package:url_launcher/',
      'package:window_manager/',
      'package:screen_retriever/',
      'package:nativeapi/',
      'package:nativeapi_flutter/',
      'package:flutter_overlay_window/',
      'package:xml/',
    ];
    final violations = <String>[];
    imports.forEach((file, uris) {
      final layer = _layerOf(file);
      if (layer != 'domain' && layer != 'core') return;
      for (final uri in uris) {
        if (forbidden.any(uri.startsWith)) violations.add('$file -> $uri');
      }
    });
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('somente app/ e main.dart instanciam implementações concretas dos ports', () {
    const concrete = [
      'data/config/shared_prefs_config_repository.dart',
      'data/news/http_news_repository.dart',
      'infrastructure/',
    ];
    final violations = <String>[];
    imports.forEach((file, uris) {
      final layer = _layerOf(file);
      if (layer == 'app' || layer == 'main' || layer == 'infrastructure' || layer == 'data') return;
      for (final uri in uris) {
        final target = _resolve(file, uri);
        if (target != null && concrete.any(target.startsWith)) violations.add('$file -> $uri');
      }
    });
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
