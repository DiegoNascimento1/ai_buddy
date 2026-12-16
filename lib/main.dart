import 'package:material_ui/material_ui.dart';

import 'app/app_dependencies.dart';
import 'app/buddy_app.dart';
import 'core/platform/platform_info.dart';
import 'data/catalogs/tips_catalog.dart';
import 'data/config/shared_prefs_config_repository.dart';
import 'domain/services/tip_selector.dart';
import 'infrastructure/window/desktop_window_service.dart';
import 'presentation/overlay/overlay_app.dart';
import 'presentation/theme/app_theme.dart';

/// Entry point do app principal (raiz de composição).
///
/// No desktop o overlay é TRANSPARENTE (só o mascote, sempre no topo,
/// arrastável). Sob Docker/Xvfb + OpenGL por software a transparência pode não
/// compor (janela preta); nesse caso defina `AI_BUDDY_OPAQUE=1`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const platform = PlatformInfo();
  final floating = platform.isDesktop && platform.environment('AI_BUDDY_OPAQUE') != '1';

  if (platform.isDesktop) {
    DesktopWindowService.initialize(transparent: floating, opaqueBackground: AppColors.paper);
  }

  runApp(
    BuddyApp(
      dependencies: AppDependencies.production(platform: platform),
      floating: floating,
    ),
  );
}

/// Entry point da BOLHA FLUTUANTE no Android.
/// Procurado pelo `flutter_overlay_window` por nome — não renomeie nem remova
/// a anotação.
@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    OverlayApp(
      configRepository: SharedPrefsConfigRepository(),
      tips: TipSelector(catalog: kTipCatalog),
    ),
  );
}
