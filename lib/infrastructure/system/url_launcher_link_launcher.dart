import 'package:url_launcher/url_launcher.dart';

import '../../core/security/url_policy.dart';
import '../../domain/ports/link_launcher.dart';

/// Abre links no navegador externo, aplicando a [UrlPolicy] antes.
///
/// Os links vêm de feeds (conteúdo não confiável); sem essa checagem, um feed
/// malicioso poderia abrir `file:` ou esquemas de protocolo do sistema.
class UrlLauncherLinkLauncher implements LinkLauncher {
  const UrlLauncherLinkLauncher();

  @override
  Future<bool> open(String url) async {
    if (!UrlPolicy.isSafeWebUrl(url)) return false;
    try {
      return await launchUrl(Uri.parse(url.trim()), mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
