import 'package:flutter/foundation.dart';

/// Torna seguro avisar ouvintes depois de um `await`.
///
/// Uma operação assíncrona (rede, clipboard, plataforma) pode terminar depois
/// que a tela foi descartada. Com este mixin, [notifyListeners] vira no-op após
/// [dispose], e [isDisposed] permite abandonar o resto da operação.
mixin DisposeSafeNotifier on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
