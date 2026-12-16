import 'package:material_ui/material_ui.dart';

import '../presentation/assistant_surface.dart';
import '../presentation/controllers/assistant_controller.dart';
import '../presentation/controllers/config_controller.dart';
import '../presentation/controllers/diary_controller.dart';
import '../presentation/controllers/news_controller.dart';
import '../presentation/controllers/settings_controller.dart';
import '../presentation/theme/app_theme.dart';
import 'app_dependencies.dart';

/// Widget raiz do app principal. Cria os controllers (ciclo de vida atrelado
/// a este widget) a partir das dependências recebidas.
class BuddyApp extends StatefulWidget {
  const BuddyApp({super.key, required this.dependencies, required this.floating});

  final AppDependencies dependencies;

  /// `true` = janela flutuante transparente (desktop).
  final bool floating;

  @override
  State<BuddyApp> createState() => _BuddyAppState();
}

class _BuddyAppState extends State<BuddyApp> {
  late final AppDependencies _deps = widget.dependencies;
  late final ConfigController _config = ConfigController(_deps.configRepository);
  late final AssistantController _assistant = AssistantController(
    config: _config,
    tips: _deps.tipSelector,
    window: _deps.windowService,
    clipboard: _deps.clipboard,
    clock: _deps.clock,
  );
  late final NewsController _news = NewsController(
    config: _config,
    repository: _deps.newsRepository,
    links: _deps.linkLauncher,
  );
  late final DiaryController _diary = DiaryController(config: _config, clipboard: _deps.clipboard, clock: _deps.clock);
  late final SettingsController _settings = SettingsController(
    config: _config,
    overlay: _deps.overlayService,
    clipboard: _deps.clipboard,
  );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await _config.load();
    if (!mounted) return;
    _assistant.start();
    await _settings.init();
  }

  @override
  void dispose() {
    _assistant.dispose();
    _news.dispose();
    _diary.dispose();
    _settings.dispose();
    _config.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.floating ? Colors.transparent : AppColors.paper;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Buddy',
      theme: buildAppTheme(background: bg),
      home: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: AssistantSurface(
            floating: widget.floating,
            config: _config,
            assistant: _assistant,
            news: _news,
            diary: _diary,
            settings: _settings,
            tipCategories: _deps.tipCategories,
            clock: _deps.clock,
          ),
        ),
      ),
    );
  }
}
