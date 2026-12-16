import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../domain/ports/overlay_service.dart';

/// [OverlayService] do Android via `flutter_overlay_window`.
///
/// A bolha roda num engine separado, com entry point `overlayMain` (main.dart).
class AndroidOverlayService implements OverlayService {
  const AndroidOverlayService();

  @override
  bool get isSupported => true;

  @override
  Future<bool> isActive() => FlutterOverlayWindow.isActive();

  @override
  Future<bool> show() async {
    if (!await FlutterOverlayWindow.isPermissionGranted()) {
      final granted = await FlutterOverlayWindow.requestPermission();
      if (granted != true) return false;
    }
    await FlutterOverlayWindow.showOverlay(
      height: 230,
      width: 270,
      alignment: OverlayAlignment.centerRight,
      enableDrag: true,
      positionGravity: PositionGravity.auto,
      overlayTitle: 'AI Buddy',
      overlayContent: 'Assistente flutuante ativo',
    );
    return true;
  }

  @override
  Future<void> close() async {
    await FlutterOverlayWindow.closeOverlay();
  }
}

/// [OverlayService] para plataformas sem bolha.
class NoopOverlayService implements OverlayService {
  const NoopOverlayService();

  @override
  bool get isSupported => false;

  @override
  Future<bool> isActive() async => false;

  @override
  Future<bool> show() async => false;

  @override
  Future<void> close() async {}
}
