import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

import '../../core/time/clock.dart';
import '../../domain/entities/tip.dart';
import '../../domain/ports/clipboard_service.dart';
import '../../domain/ports/window_service.dart';
import '../../domain/services/interest_profile.dart';
import '../../domain/services/tip_selector.dart';
import 'config_controller.dart';
import 'dispose_safe_notifier.dart';

/// Painéis que podem ocupar a superfície do assistente.
enum AssistantPanel { none, news, settings, onboarding, diary }

/// Conteúdo do balão de fala.
@immutable
class SpeechBubble {
  const SpeechBubble({required this.label, required this.text, this.tip});

  final String label;
  final String text;

  /// Dica exibida (permite 👍/👎/copiar). `null` para mensagens do sistema.
  final Tip? tip;

  bool get rateable => tip != null;
}

/// Estado e comportamento da superfície principal: mascote, balão, botões,
/// painel aberto, dicas automáticas, onboarding e tamanho da janela.
class AssistantController extends ChangeNotifier with DisposeSafeNotifier {
  AssistantController({
    required this._config,
    required this._tips,
    required this._window,
    required this._clipboard,
    this._clock = const SystemClock(),
  });

  final ConfigController _config;
  final TipSelector _tips;
  final WindowService _window;
  final ClipboardService _clipboard;
  final Clock _clock;

  // Tamanhos da janela no desktop: cresce/encolhe conforme o conteúdo aberto.
  static const idleSize = Size(176, 190); // só o mascote
  static const expandedSize = Size(372, 280); // mascote + balão/botões
  static const panelSize = Size(392, 560); // painel aberto

  static const _bubbleDuration = Duration(seconds: 9);

  AssistantPanel _panel = AssistantPanel.none;
  SpeechBubble? _bubble;
  bool _bubbleVisible = false;
  bool _talking = false;
  bool _buttonsVisible = false;
  int _waveTick = 0;
  Tip? _lastTip;
  final Set<String> _onboardingChoices = {};

  Timer? _autoTip, _talkStop, _hideBubble;
  final Set<Timer> _oneShots = {};
  (bool, int)? _autoTipKey;
  Size? _requestedWindowSize;

  AssistantPanel get panel => _panel;
  SpeechBubble? get bubble => _bubble;
  bool get bubbleVisible => _bubbleVisible;
  bool get talking => _talking;
  bool get buttonsVisible => _buttonsVisible;
  int get waveTick => _waveTick;
  Set<String> get onboardingChoices => Set.unmodifiable(_onboardingChoices);
  bool get canControlWindow => _window.isSupported;

  /// Tamanho de janela que comporta o que está aberto.
  Size get windowSize {
    if (_panel != AssistantPanel.none) return panelSize;
    if (_bubbleVisible || _buttonsVisible) return expandedSize;
    return idleSize;
  }

  /// Inicia após a configuração ser carregada: agenda as dicas e mostra a
  /// saudação (ou o onboarding na 1ª execução).
  void start() {
    _config.addListener(_onConfigChanged);
    _onConfigChanged();
    if (!_config.config.onboarded) {
      // Atraso: em alguns desktops a janela ainda não aceita setBounds no boot.
      _after(const Duration(milliseconds: 900), () => _setPanel(AssistantPanel.onboarding));
      return;
    }
    _after(const Duration(milliseconds: 500), () {
      _waveTick++;
      _emit();
    });
    _after(const Duration(seconds: 1), () {
      _say(
        SpeechBubble(
          label: '${_greeting()}, eu sou o AI Buddy',
          text: 'Toque em mim pra uma dica. Dois toques abrem o menu (notícias e ajustes). 👋',
        ),
      );
    });
  }

  // ------------------------------------------------------------------ dicas

  void showTip() {
    final tip = _tips.next(_config.config, previous: _lastTip);
    _lastTip = tip;
    _say(SpeechBubble(label: tip.category, text: tip.text, tip: tip));
  }

  void rateCurrentTip({required bool liked}) {
    final tip = _bubble?.tip;
    if (tip == null) return;
    _config.update((c) => c.copyWith(interest: InterestProfile.rate(c.interest, tip.category, liked: liked)));
    _say(
      SpeechBubble(
        label: 'Perfil',
        text: liked
            ? 'Boa! Vou priorizar dicas de "${tip.category}". 😊'
            : 'Ok, vou mostrar menos de "${tip.category}".',
      ),
    );
  }

  Future<void> copyBubble() async {
    final text = _bubble?.text;
    if (text != null) await _clipboard.copy(text);
  }

  void closeBubble() {
    if (!_bubbleVisible) return;
    _bubbleVisible = false;
    _emit();
  }

  // ------------------------------------------------------- painéis e botões

  void toggleButtons() {
    _buttonsVisible = !_buttonsVisible;
    _emit();
  }

  /// Abre [panel]; se ele já estiver aberto, fecha.
  void togglePanel(AssistantPanel panel) => _setPanel(_panel == panel ? AssistantPanel.none : panel);

  void closePanel() => _setPanel(AssistantPanel.none);

  void _setPanel(AssistantPanel panel) {
    _panel = panel;
    if (panel != AssistantPanel.none) _bubbleVisible = false;
    _emit();
  }

  // -------------------------------------------------------------- onboarding

  void toggleOnboardingChoice(String category) {
    if (!_onboardingChoices.remove(category)) _onboardingChoices.add(category);
    _emit();
  }

  void finishOnboarding() {
    final choices = Set.of(_onboardingChoices);
    _config.update((c) => c.copyWith(onboarded: true, interest: InterestProfile.seed(c.interest, choices)));
    _setPanel(AssistantPanel.none);
    _after(const Duration(milliseconds: 400), () {
      _say(
        SpeechBubble(
          label: '${_greeting()}!',
          text: 'Perfil pronto! Vou priorizar o que você curte. Toque em mim quando quiser. 👋',
        ),
      );
    });
  }

  // ------------------------------------------------------------------ janela

  Future<void> startDragging() => _window.startDragging();

  Future<void> minimize() => _window.minimize();

  Future<void> quit() => _window.quit();

  // ---------------------------------------------------------------- internos

  void _say(SpeechBubble bubble) {
    _bubble = bubble;
    _bubbleVisible = true;
    _talking = true;
    _panel = AssistantPanel.none;
    _emit();

    final talkMs = (1200 + bubble.text.length * 28).clamp(1200, 4500);
    _talkStop?.cancel();
    _talkStop = Timer(Duration(milliseconds: talkMs), () {
      _talking = false;
      _emit();
    });
    _hideBubble?.cancel();
    _hideBubble = Timer(_bubbleDuration, closeBubble);
  }

  void _onConfigChanged() {
    final cfg = _config.config;
    // Diário desligado com o painel aberto: fecha o painel.
    if (!cfg.dayLogEnabled && _panel == AssistantPanel.diary) _setPanel(AssistantPanel.none);

    final key = (cfg.autoTipsActive, cfg.effectiveTipIntervalHours);
    if (key == _autoTipKey) return;
    _autoTipKey = key;
    _autoTip?.cancel();
    _autoTip = null;
    if (cfg.autoTipsActive) {
      _autoTip = Timer.periodic(Duration(hours: cfg.effectiveTipIntervalHours), (_) {
        if (_panel == AssistantPanel.none) showTip();
      });
    }
  }

  String _greeting() {
    final h = _clock.now().hour;
    if (h < 12) return 'Bom dia';
    if (h < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  void _after(Duration delay, VoidCallback action) {
    late final Timer timer;
    timer = Timer(delay, () {
      _oneShots.remove(timer);
      if (!isDisposed) action();
    });
    _oneShots.add(timer);
  }

  void _emit() {
    if (isDisposed) return;
    notifyListeners();
    _syncWindowSize();
  }

  void _syncWindowSize() {
    if (!_window.isSupported) return;
    final target = windowSize;
    if (target == _requestedWindowSize) return;
    _requestedWindowSize = target;
    // A janela pode estar em transição/encerrando: falha aqui não é fatal.
    unawaited(
      _window.resizeAnchored(target).catchError((Object _) {
        _requestedWindowSize = null;
      }),
    );
  }

  @override
  void dispose() {
    _config.removeListener(_onConfigChanged);
    _autoTip?.cancel();
    _talkStop?.cancel();
    _hideBubble?.cancel();
    for (final t in _oneShots) {
      t.cancel();
    }
    _oneShots.clear();
    super.dispose();
  }
}
