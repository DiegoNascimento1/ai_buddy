import '../entities/buddy_config.dart';

/// Persistência das preferências do usuário.
abstract interface class ConfigRepository {
  /// Lê a configuração salva. Nunca lança: dados ausentes ou corrompidos
  /// voltam como valores padrão.
  Future<BuddyConfig> load();

  /// Grava a configuração completa.
  Future<void> save(BuddyConfig config);
}
