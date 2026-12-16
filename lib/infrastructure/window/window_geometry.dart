import 'dart:ui';

/// Cálculos de posição da janela (puros, testáveis sem plataforma).
abstract final class WindowGeometry {
  /// Novo retângulo com [size], mantendo FIXO o canto inferior direito de
  /// [current] (onde fica o mascote).
  static Rect anchorBottomRight(Rect current, Size size) =>
      Rect.fromLTWH(current.right - size.width, current.bottom - size.height, size.width, size.height);

  /// Posição inicial: [size] encostado no canto inferior direito de [workArea]
  /// (a área útil do monitor, sem barra de tarefas/dock).
  static Rect alignBottomRight(Size size, Rect workArea) =>
      Rect.fromLTWH(workArea.right - size.width, workArea.bottom - size.height, size.width, size.height);

  /// Escolhe a área visível que contém o centro de [r] (ou [fallback]).
  static Rect pickScreen(Rect r, List<Rect> screens, Rect fallback) {
    for (final s in screens) {
      if (s.contains(r.center)) return s;
    }
    return fallback;
  }

  /// Desloca [r] para caber inteiro em [screen] (sem redimensionar).
  static Rect clampInto(Rect r, Rect screen) {
    var left = r.left;
    var top = r.top;
    if (left + r.width > screen.right) left = screen.right - r.width;
    if (top + r.height > screen.bottom) top = screen.bottom - r.height;
    if (left < screen.left) left = screen.left;
    if (top < screen.top) top = screen.top;
    return Rect.fromLTWH(left, top, r.width, r.height);
  }
}
