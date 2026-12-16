/// Política de URLs aceitas pelo app.
///
/// Links e feeds vêm de conteúdo externo (RSS/OPML) e não são confiáveis.
/// Só aceitamos `http`/`https` com host: isso bloqueia `file:`, `javascript:`,
/// `data:` e esquemas de protocolo do sistema operacional (ex.: `ms-msdt:`,
/// `search-ms:`), que podem disparar ações locais quando abertos.
abstract final class UrlPolicy {
  static const _allowedSchemes = {'http', 'https'};

  /// `true` se [raw] é um link web seguro para buscar ou abrir.
  static bool isSafeWebUrl(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return false;
    return _allowedSchemes.contains(uri.scheme.toLowerCase()) && uri.host.isNotEmpty;
  }
}
