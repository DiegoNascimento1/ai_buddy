/// Abre links no navegador do sistema.
abstract interface class LinkLauncher {
  /// Retorna `false` se o link foi recusado pela política de URLs ou não abriu.
  Future<bool> open(String url);
}
