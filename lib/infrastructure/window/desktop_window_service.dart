import 'dart:ui';

import 'package:flutter/painting.dart' show Alignment;
import 'package:screen_retriever/screen_retriever.dart';
import 'package:window_manager/window_manager.dart';

import '../../domain/ports/window_service.dart';
import 'window_geometry.dart';

/// [WindowService] para Windows, macOS e Linux via `window_manager`.
class DesktopWindowService implements WindowService {
  const DesktopWindowService();

  /// Tamanho inicial: só o mascote.
  static const initialSize = Size(176, 190);

  /// Prepara a janela flutuante antes do `runApp`: sem moldura, sempre no
  /// topo, no canto inferior direito. [transparent] = só o mascote aparece.
  static Future<void> initialize({required bool transparent, required Color opaqueBackground}) async {
    await windowManager.ensureInitialized();
    final bg = transparent ? const Color(0x00000000) : opaqueBackground;
    final options = WindowOptions(
      size: initialSize,
      backgroundColor: bg,
      skipTaskbar: false, // mantém a entrada na barra de tarefas para restaurar
      titleBarStyle: TitleBarStyle.hidden,
      alwaysOnTop: true,
      windowButtonVisibility: false,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setAsFrameless();
      await windowManager.setBackgroundColor(bg);
      await windowManager.setAlwaysOnTop(true);
      await windowManager.setResizable(false);
      await windowManager.setAlignment(Alignment.bottomRight);
      await windowManager.show();
    });
  }

  @override
  bool get isSupported => true;

  @override
  Future<void> resizeAnchored(Size size) async {
    final current = await windowManager.getBounds();
    if (current.width == size.width && current.height == size.height) return;
    final target = WindowGeometry.anchorBottomRight(current, size);
    await windowManager.setBounds(await _clampToScreen(target));
  }

  /// Mantém a janela 100% dentro do monitor onde ela está (multi-monitor).
  Future<Rect> _clampToScreen(Rect r) async {
    try {
      final displays = await screenRetriever.getAllDisplays();
      final primary = await screenRetriever.getPrimaryDisplay();
      final screen = WindowGeometry.pickScreen(r, [for (final d in displays) _visibleArea(d)], _visibleArea(primary));
      return WindowGeometry.clampInto(r, screen);
    } on Exception {
      // Sem informação de tela: ao menos não deixa passar do canto superior esquerdo.
      return WindowGeometry.clampInto(r, Rect.fromLTWH(0, 0, double.infinity, double.infinity));
    }
  }

  static Rect _visibleArea(Display d) {
    final p = d.visiblePosition ?? Offset.zero;
    final s = d.visibleSize ?? d.size;
    return Rect.fromLTWH(p.dx, p.dy, s.width, s.height);
  }

  @override
  Future<void> startDragging() => windowManager.startDragging();

  @override
  Future<void> minimize() => windowManager.minimize();

  @override
  Future<void> quit() => windowManager.destroy();
}
