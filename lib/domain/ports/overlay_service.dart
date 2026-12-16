/// Bolha flutuante sobre outros apps (Android).
abstract interface class OverlayService {
  bool get isSupported;

  /// A bolha está aberta agora?
  Future<bool> isActive();

  /// Pede a permissão (se preciso) e abre a bolha. Retorna `true` se abriu.
  Future<bool> show();

  Future<void> close();
}
