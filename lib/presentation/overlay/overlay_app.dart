import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/buddy_config.dart';
import '../../domain/entities/tip.dart';
import '../../domain/ports/config_repository.dart';
import '../../domain/services/tip_selector.dart';
import '../mascot/mascot_view.dart';
import '../theme/app_theme.dart';

/// App que roda DENTRO da bolha flutuante do Android (engine separado,
/// entry point `overlayMain`). Lê a mesma configuração do app principal.
class OverlayApp extends StatelessWidget {
  const OverlayApp({super.key, required this.configRepository, required this.tips});

  final ConfigRepository configRepository;
  final TipSelector tips;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(background: Colors.transparent),
      home: Material(
        color: Colors.transparent,
        child: _OverlayBuddy(configRepository: configRepository, tips: tips),
      ),
    );
  }
}

class _OverlayBuddy extends StatefulWidget {
  const _OverlayBuddy({required this.configRepository, required this.tips});

  final ConfigRepository configRepository;
  final TipSelector tips;

  @override
  State<_OverlayBuddy> createState() => _OverlayBuddyState();
}

class _OverlayBuddyState extends State<_OverlayBuddy> {
  BuddyConfig _config = BuddyConfig();
  Tip? _tip;
  bool _show = false;
  bool _talking = false;
  int _waveTick = 0;
  Timer? _stopTalk, _hide, _auto, _wave, _first;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  // Respeita categorias desligadas, dicas próprias, modo silencioso e intervalo.
  Future<void> _boot() async {
    final cfg = await widget.configRepository.load();
    if (!mounted) return;
    setState(() {
      _config = cfg;
      _tip = widget.tips.next(cfg);
    });
    _wave = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _waveTick++);
    });
    _first = Timer(const Duration(milliseconds: 900), _present);
    if (cfg.autoTipsActive) {
      _auto = Timer.periodic(Duration(hours: cfg.effectiveTipIntervalHours), (_) => _next());
    }
  }

  void _present() {
    final tip = _tip;
    if (!mounted || tip == null) return;
    setState(() {
      _show = true;
      _talking = true;
    });
    final ms = (1200 + tip.text.length * 28).clamp(1200, 4500);
    _stopTalk?.cancel();
    _stopTalk = Timer(Duration(milliseconds: ms), () {
      if (mounted) setState(() => _talking = false);
    });
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _show = false);
    });
  }

  void _next() {
    if (!mounted) return;
    setState(() => _tip = widget.tips.next(_config, previous: _tip));
    _present();
  }

  @override
  void dispose() {
    for (final t in [_stopTalk, _hide, _auto, _wave, _first]) {
      t?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tip = _tip;
    return Stack(
      children: [
        Positioned(
          left: 6,
          top: 6,
          right: 96,
          child: IgnorePointer(
            ignoring: !_show,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _show ? 1 : 0,
              child: tip == null
                  ? const SizedBox.shrink()
                  : Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
                      decoration: BoxDecoration(
                        color: AppColors.ivory,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: kCardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tip.category.toUpperCase(),
                            style: AppText.display(9.5, color: AppColors.clayDark).copyWith(letterSpacing: 0.7),
                          ),
                          const SizedBox(height: 3),
                          Text(tip.text, style: AppText.body(11.5, height: 1.4)),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: MascotView(size: 92, talking: _talking, waveTick: _waveTick, onTap: _next),
        ),
      ],
    );
  }
}
