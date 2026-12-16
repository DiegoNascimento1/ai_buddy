import 'dart:ui';

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:screen_retriever/screen_retriever.dart' show Display, DisplayManager;
import 'package:window_manager/window_manager.dart';

import '../../domain/ports/window_service.dart';
import 'window_geometry.dart';

/// [WindowService] para Windows, macOS e Linux via `window_manager` (nativeapi).
class DesktopWindowService implements WindowService {
  const DesktopWindowService();

  /// Tamanho inicial: só o mascote.
  static const initialSize = Size(176, 190);

  /// Prepara a janela flutuante antes do `runApp`: sem moldura, sempre no
  /// topo, no canto inferior direito. [transparent] = só o mascote aparece.
  ///
  /// Se a janela nativa ainda não existir neste ponto, a configuração é feita
  /// logo após o primeiro frame.
  static void initialize({required bool transparent, required Color opaqueBackground}) {
    final bg = transparent ? const Color(0x00000000) : opaqueBackground;
    final window = WindowManager.instance.getCurrent();
    if (window != null) {
      _configure(window, bg);
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final late = WindowManager.instance.getCurrent();
      if (late != null) _configure(late, bg);
    });
  }

  static void _configure(Window window, Color background) {
    // `setFrameless` já esconde a barra de título e os botões nativos. Não
    // ajuste `titleBarStyle` depois dele: no Windows isso devolve a moldura.
    window
      ..backgroundColor = background.toNative()
      ..setFrameless(true)
      ..isAlwaysOnTop = true
      ..isResizable = false;
    final workArea = _primaryWorkArea();
    if (workArea != null) {
      window.bounds = WindowGeometry.alignBottomRight(initialSize, workArea).toNative();
    } else {
      window.setSize(initialSize.toNative(), false);
    }
    window.show();
  }

  @override
  bool get isSupported => true;

  @override
  Future<void> resizeAnchored(Size size) async {
    final window = WindowManager.instance.getCurrent();
    if (window == null) return;
    final current = window.bounds.toRect();
    if (current.width == size.width && current.height == size.height) return;
    final target = WindowGeometry.anchorBottomRight(current, size);
    window.bounds = _clampToScreen(target).toNative();
  }

  /// Mantém a janela 100% dentro do monitor onde ela está (multi-monitor).
  static Rect _clampToScreen(Rect r) {
    final screens = _withDisplays((all) => [for (final d in all) d.workArea.toRect()]) ?? const <Rect>[];
    final primary = _primaryWorkArea() ?? _unbounded;
    return WindowGeometry.clampInto(r, WindowGeometry.pickScreen(r, screens, primary));
  }

  static Rect? _primaryWorkArea() => _withDisplays<Rect?>((all) {
    for (final d in all) {
      if (d.isPrimary) return d.workArea.toRect();
    }
    return all.isEmpty ? null : all.first.workArea.toRect();
  });

  /// Lê os monitores e libera os handles nativos logo em seguida. Sem
  /// informação de tela (plataforma não respondeu), retorna `null`.
  static T? _withDisplays<T>(T Function(List<Display> displays) read) {
    List<Display> displays;
    try {
      displays = DisplayManager.instance.getAll();
    } on Object {
      return null;
    }
    try {
      return read(displays);
    } finally {
      for (final d in displays) {
        d.dispose();
      }
    }
  }

  /// Sem informação de tela: ao menos não deixa passar do canto superior esquerdo.
  static const _unbounded = Rect.fromLTWH(0, 0, double.infinity, double.infinity);

  @override
  Future<void> startDragging() async => WindowManager.instance.getCurrent()?.startDragging();

  @override
  Future<void> minimize() async => WindowManager.instance.getCurrent()?.minimize();

  @override
  Future<void> quit() async => WindowManager.instance.getCurrent()?.close();
}
