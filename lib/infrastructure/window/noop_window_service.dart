import 'dart:ui';

import '../../domain/ports/window_service.dart';

/// [WindowService] para plataformas sem janela flutuante (web, Android, iOS).
class NoopWindowService implements WindowService {
  const NoopWindowService();

  @override
  bool get isSupported => false;

  @override
  Future<void> resizeAnchored(Size size) async {}

  @override
  Future<void> startDragging() async {}

  @override
  Future<void> minimize() async {}

  @override
  Future<void> quit() async {}
}
