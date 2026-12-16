import 'package:flutter/foundation.dart';

// Variáveis de ambiente só existem no nativo. O stub é o padrão (web/wasm) e
// a versão com dart:io só entra quando a biblioteca existe.
import 'env_stub.dart' if (dart.library.io) 'env_io.dart' as env;

/// Informações sobre a plataforma em execução, sem depender de `dart:io`
/// (seguro para web e wasm).
class PlatformInfo {
  const PlatformInfo();

  bool get isWeb => kIsWeb;

  bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Valor de uma variável de ambiente (sempre `null` na web).
  String? environment(String key) => env.readEnv(key);
}
