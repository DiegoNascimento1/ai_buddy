import '../core/platform/platform_info.dart';
import '../core/time/clock.dart';
import '../data/catalogs/tips_catalog.dart';
import '../data/config/shared_prefs_config_repository.dart';
import '../data/news/http_news_repository.dart';
import '../domain/ports/clipboard_service.dart';
import '../domain/ports/config_repository.dart';
import '../domain/ports/link_launcher.dart';
import '../domain/ports/news_repository.dart';
import '../domain/ports/overlay_service.dart';
import '../domain/ports/window_service.dart';
import '../domain/services/tip_selector.dart';
import '../infrastructure/overlay/android_overlay_service.dart';
import '../infrastructure/system/system_clipboard_service.dart';
import '../infrastructure/system/url_launcher_link_launcher.dart';
import '../infrastructure/window/desktop_window_service.dart';
import '../infrastructure/window/noop_window_service.dart';

/// Conjunto de dependências do app (injeção de dependência manual).
///
/// Só a raiz de composição ([AppDependencies.production]) conhece as classes
/// concretas; o resto do app depende apenas das interfaces em `domain/ports`.
/// Nos testes, monte um [AppDependencies] com implementações falsas.
class AppDependencies {
  const AppDependencies({
    required this.platform,
    required this.clock,
    required this.configRepository,
    required this.newsRepository,
    required this.windowService,
    required this.overlayService,
    required this.linkLauncher,
    required this.clipboard,
    required this.tipSelector,
    required this.tipCategories,
  });

  factory AppDependencies.production({PlatformInfo platform = const PlatformInfo()}) {
    const clock = SystemClock();
    return AppDependencies(
      platform: platform,
      clock: clock,
      configRepository: SharedPrefsConfigRepository(),
      newsRepository: HttpNewsRepository(
        corsProxyPrefix: platform.isWeb && _rssProxy.isNotEmpty ? _rssProxy : null,
        userAgent: platform.isWeb ? null : HttpNewsRepository.defaultUserAgent,
      ),
      windowService: platform.isDesktop ? const DesktopWindowService() : const NoopWindowService(),
      overlayService: platform.isAndroid ? const AndroidOverlayService() : const NoopOverlayService(),
      linkLauncher: const UrlLauncherLinkLauncher(),
      clipboard: const SystemClipboardService(),
      tipSelector: TipSelector(catalog: kTipCatalog, clock: clock),
      tipCategories: tipCategoriesOf(kTipCatalog),
    );
  }

  /// Proxy CORS usado só na web (feeds de outra origem são bloqueados pelo
  /// navegador). Troque no build: `--dart-define=RSS_PROXY=https://seu-proxy/?url=`.
  /// Vazio desliga o proxy.
  static const _rssProxy = String.fromEnvironment('RSS_PROXY', defaultValue: 'https://api.allorigins.win/raw?url=');

  final PlatformInfo platform;
  final Clock clock;
  final ConfigRepository configRepository;
  final NewsRepository newsRepository;
  final WindowService windowService;
  final OverlayService overlayService;
  final LinkLauncher linkLauncher;
  final ClipboardService clipboard;
  final TipSelector tipSelector;
  final List<String> tipCategories;
}
