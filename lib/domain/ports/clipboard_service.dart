/// Área de transferência do sistema.
abstract interface class ClipboardService {
  Future<void> copy(String text);
}
