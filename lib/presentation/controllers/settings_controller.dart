import 'package:flutter/foundation.dart';

import '../../core/security/url_policy.dart';
import '../../data/catalogs/news_catalog.dart';
import '../../data/news/opml_codec.dart';
import '../../domain/entities/buddy_config.dart';
import '../../domain/entities/custom_feed.dart';
import '../../domain/ports/clipboard_service.dart';
import '../../domain/ports/overlay_service.dart';
import 'config_controller.dart';
import 'dispose_safe_notifier.dart';

/// Ações da tela de Configurações e estado da bolha do Android.
class SettingsController extends ChangeNotifier with DisposeSafeNotifier {
  SettingsController({required this._config, required this._overlay, required this._clipboard});

  final ConfigController _config;
  final OverlayService _overlay;
  final ClipboardService _clipboard;

  /// Presets de frequência das dicas automáticas: (horas, rótulo).
  static const tipIntervals = <(int, String)>[
    (1, '1h'),
    (6, '6h'),
    (12, '12h'),
    (24, '1 dia'),
    (48, '2 dias'),
    (168, '1 semana'),
  ];

  bool _overlayOn = false;

  bool get overlaySupported => _overlay.isSupported;
  bool get overlayOn => _overlayOn;

  /// Lê o estado real da bolha (ela pode continuar aberta entre execuções).
  Future<void> init() async {
    if (!_overlay.isSupported) return;
    try {
      _overlayOn = await _overlay.isActive();
      notifyListeners();
    } on Exception {
      // Mantém "desligado" se a plataforma não responder.
    }
  }

  // ------------------------------------------------------------- preferências

  void setTipsEnabled(bool v) => _config.update((c) => c.copyWith(tipsEnabled: v));
  void setMuted(bool v) => _config.update((c) => c.copyWith(muted: v));
  void setDailyTip(bool v) => _config.update((c) => c.copyWith(dailyTip: v));
  void setDayLogEnabled(bool v) => _config.update((c) => c.copyWith(dayLogEnabled: v));
  void setTipInterval(int hours) => _config.update((c) => c.copyWith(tipIntervalHours: hours));

  void toggleTopic(String id) => _config.update((c) => c.copyWith(disabledTabs: toggleIn(c.disabledTabs, id)));
  void toggleProvider(String id) =>
      _config.update((c) => c.copyWith(enabledProviders: toggleIn(c.enabledProviders, id)));
  void toggleTipCategory(String cat) =>
      _config.update((c) => c.copyWith(disabledTipCats: toggleIn(c.disabledTipCats, cat)));

  void resetProfile() => _config.update((c) => c.copyWith(interest: const {}));

  // ----------------------------------------------------------------- feeds

  /// Adiciona um feed por URL. Retorna `false` se a URL for recusada ou repetida.
  bool addFeed(String rawUrl) {
    final url = rawUrl.trim();
    if (!UrlPolicy.isSafeWebUrl(url)) return false;
    if (_config.config.customFeeds.any((f) => f.url == url)) return false;
    final host = Uri.parse(url).host.replaceFirst(RegExp(r'^www\.'), '');
    _config.update((c) => c.copyWith(customFeeds: [...c.customFeeds, CustomFeed(host, url)]));
    return true;
  }

  void removeFeed(CustomFeed feed) => _config.update(
    (c) => c.copyWith(
      customFeeds: [
        for (final f in c.customFeeds)
          if (f != feed) f,
      ],
    ),
  );

  /// Importa feeds de um OPML, sem duplicar URLs. Retorna quantos entraram.
  int importOpml(String opml) {
    final existing = {for (final f in _config.config.customFeeds) f.url};
    final fresh = [
      for (final f in OpmlCodec.decode(opml))
        if (existing.add(f.url)) f,
    ];
    if (fresh.isNotEmpty) {
      _config.update((c) => c.copyWith(customFeeds: [...c.customFeeds, ...fresh]));
    }
    return fresh.length;
  }

  /// Gera o OPML dos veículos ligados + feeds próprios e copia.
  Future<String> exportOpml() async {
    final cfg = _config.config;
    final opml = OpmlCodec.encode([
      for (final p in NewsCatalog.providers)
        if (cfg.enabledProviders.contains(p.id)) CustomFeed(p.label, p.url),
      ...cfg.customFeeds,
    ]);
    await _clipboard.copy(opml);
    return opml;
  }

  // ------------------------------------------------------------ dicas próprias

  void addCustomTip(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    _config.update((c) => c.copyWith(customTips: [...c.customTips, t]));
  }

  void removeCustomTip(int index) => _config.update((c) => c.copyWith(customTips: [...c.customTips]..removeAt(index)));

  // ------------------------------------------------------------------ bolha

  Future<void> setOverlay(bool on) async {
    if (!_overlay.isSupported) return;
    try {
      if (on) {
        _overlayOn = await _overlay.show();
      } else {
        await _overlay.close();
        _overlayOn = false;
      }
    } on Exception {
      _overlayOn = await _overlay.isActive().catchError((Object _) => false);
    }
    notifyListeners();
  }
}
