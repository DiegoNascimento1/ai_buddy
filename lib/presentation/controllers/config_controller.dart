import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/buddy_config.dart';
import '../../domain/ports/config_repository.dart';
import 'dispose_safe_notifier.dart';

/// Dono único do [BuddyConfig] em memória.
///
/// Toda alteração passa por [update]: aplica a mudança (imutável), avisa os
/// ouvintes e persiste. Os demais controllers observam este para reagir a
/// mudanças (ex.: reagendar as dicas quando o intervalo muda).
class ConfigController extends ChangeNotifier with DisposeSafeNotifier {
  ConfigController(this._repository);

  final ConfigRepository _repository;
  BuddyConfig _config = BuddyConfig();

  /// `true` se a leitura falhou: o app segue com os padrões, mas não grava,
  /// para não sobrescrever no disco os dados que não conseguiu ler.
  bool _readOnly = false;

  BuddyConfig get config => _config;

  /// Carrega a configuração salva. Nunca lança: em caso de falha, reporta o
  /// erro e continua com os padrões em modo somente leitura.
  Future<void> load() async {
    try {
      _config = await _repository.load();
    } on Object catch (error, stack) {
      _readOnly = true;
      _report(error, stack, 'ao carregar as configurações');
    }
    notifyListeners();
  }

  /// Aplica [change] sobre o estado atual e salva.
  void update(BuddyConfig Function(BuddyConfig current) change) {
    final next = change(_config);
    if (identical(next, _config)) return;
    _config = next;
    notifyListeners();
    if (_readOnly) return;
    unawaited(
      _repository.save(next).catchError((Object error, StackTrace stack) {
        _report(error, stack, 'ao salvar as configurações');
      }),
    );
  }

  static void _report(Object error, StackTrace stack, String context) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'ai_buddy config',
        context: ErrorDescription(context),
      ),
    );
  }
}
