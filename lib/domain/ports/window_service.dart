import 'dart:ui' show Size;

/// Controle da janela flutuante do desktop.
///
/// Em plataformas sem janela própria (web, mobile) usa-se uma implementação
/// "no-op" com [isSupported] = `false`, substituível sem mudar quem a usa.
abstract interface class WindowService {
  bool get isSupported;

  /// Redimensiona mantendo fixo o canto inferior direito (onde fica o mascote)
  /// e sem deixar a janela sair do monitor.
  Future<void> resizeAnchored(Size size);

  Future<void> startDragging();

  Future<void> minimize();

  Future<void> quit();
}
