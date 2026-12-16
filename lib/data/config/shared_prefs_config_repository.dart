import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/buddy_config.dart';
import '../../domain/entities/custom_feed.dart';
import '../../domain/entities/day_entry.dart';
import '../../domain/ports/config_repository.dart';

/// [ConfigRepository] sobre `shared_preferences` (todas as plataformas).
///
/// As chaves são as mesmas desde a primeira versão: mudar uma delas apaga as
/// preferências de quem já usa o app. Os mapeamentos JSON ficam aqui, fora das
/// entidades, para o domínio não conhecer o formato de armazenamento.
class SharedPrefsConfigRepository implements ConfigRepository {
  SharedPrefsConfigRepository({Future<SharedPreferences> Function()? prefs})
    : _prefs = prefs ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefs;

  /// Fila de gravações: garante que saves disparados em sequência rápida não
  /// se intercalem e que o último estado seja o que fica no disco.
  Future<void> _pending = Future.value();

  static const _kTips = 'tipsEnabled';
  static const _kMuted = 'muted';
  static const _kFeeds = 'customFeeds';
  static const _kDisabledTabs = 'disabledTabs';
  static const _kDisabledTipCats = 'disabledTipCats';
  static const _kEnabledProviders = 'enabledProviders';
  static const _kTipInterval = 'tipIntervalHours';
  static const _kCustomTips = 'customTips';
  static const _kInterest = 'interest';
  static const _kDailyTip = 'dailyTip';
  static const _kDayLogOn = 'dayLogEnabled';
  static const _kDayLog = 'dayLog';
  static const _kOnboarded = 'onboarded';

  /// Leitura tolerante: chave com tipo inesperado volta ao padrão e item
  /// inválido de uma lista é descartado, para um dado ruim nunca impedir o app
  /// de abrir (nem levar a uma gravação que apague o resto).
  @override
  Future<BuddyConfig> load() async {
    final p = await _prefs();
    return BuddyConfig(
      tipsEnabled: _bool(p, _kTips) ?? true,
      muted: _bool(p, _kMuted) ?? false,
      tipIntervalHours: _int(p, _kTipInterval) ?? BuddyConfig.defaultTipIntervalHours,
      dailyTip: _bool(p, _kDailyTip) ?? false,
      onboarded: _bool(p, _kOnboarded) ?? false,
      dayLogEnabled: _bool(p, _kDayLogOn) ?? false,
      dayLog: _decodeList(_string(p, _kDayLog), dayEntryFromJson),
      customFeeds: _decodeList(_string(p, _kFeeds), customFeedFromJson),
      disabledTabs: _strings(p, _kDisabledTabs).toSet(),
      disabledTipCats: _strings(p, _kDisabledTipCats).toSet(),
      enabledProviders: _strings(p, _kEnabledProviders).toSet(),
      customTips: _strings(p, _kCustomTips),
      interest: _decodeInterest(_string(p, _kInterest)),
    );
  }

  static bool? _bool(SharedPreferences p, String key) => switch (p.get(key)) {
    final bool v => v,
    _ => null,
  };

  static int? _int(SharedPreferences p, String key) => switch (p.get(key)) {
    final int v => v,
    _ => null,
  };

  static String? _string(SharedPreferences p, String key) => switch (p.get(key)) {
    final String v => v,
    _ => null,
  };

  static List<String> _strings(SharedPreferences p, String key) => switch (p.get(key)) {
    final List<Object?> v => [
      for (final e in v)
        if (e is String) e,
    ],
    _ => const [],
  };

  @override
  Future<void> save(BuddyConfig c) {
    final next = _pending.then((_) => _write(c));
    // A fila continua mesmo se uma gravação falhar; o erro vai para quem chamou.
    _pending = next.catchError((Object _) {});
    return next;
  }

  Future<void> _write(BuddyConfig c) async {
    final p = await _prefs();
    await p.setBool(_kTips, c.tipsEnabled);
    await p.setBool(_kMuted, c.muted);
    await p.setInt(_kTipInterval, c.tipIntervalHours);
    await p.setBool(_kDailyTip, c.dailyTip);
    await p.setBool(_kOnboarded, c.onboarded);
    await p.setBool(_kDayLogOn, c.dayLogEnabled);
    await p.setString(_kDayLog, jsonEncode([for (final e in c.dayLog) dayEntryToJson(e)]));
    await p.setString(_kFeeds, jsonEncode([for (final f in c.customFeeds) customFeedToJson(f)]));
    await p.setStringList(_kDisabledTabs, c.disabledTabs.toList());
    await p.setStringList(_kDisabledTipCats, c.disabledTipCats.toList());
    await p.setStringList(_kEnabledProviders, c.enabledProviders.toList());
    await p.setStringList(_kCustomTips, c.customTips.toList());
    await p.setString(_kInterest, jsonEncode(c.interest));
  }

  // ------------------------------------------------------------ mapeamentos

  static Map<String, Object?> customFeedToJson(CustomFeed f) => {'label': f.label, 'url': f.url};

  /// `null` quando o item não tem URL em texto (é descartado na leitura).
  static CustomFeed? customFeedFromJson(Map<String, dynamic> j) {
    final url = j['url'];
    if (url is! String || url.isEmpty) return null;
    final label = j['label'];
    return CustomFeed(label is String && label.isNotEmpty ? label : 'Feed', url);
  }

  static Map<String, Object?> dayEntryToJson(DayEntry e) => {'d': e.date, 't': e.time, 'x': e.text};

  /// `null` quando falta algum campo ou ele não é texto.
  static DayEntry? dayEntryFromJson(Map<String, dynamic> j) => switch ((j['d'], j['t'], j['x'])) {
    (final String d, final String t, final String x) => DayEntry(d, t, x),
    _ => null,
  };

  /// Lista JSON tolerante: dado corrompido vira lista vazia; item inválido é ignorado.
  static List<T> _decodeList<T extends Object>(String? raw, T? Function(Map<String, dynamic>) fromJson) {
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final e in decoded)
          if (e is Map<String, dynamic>) ?fromJson(e),
      ];
    } on FormatException {
      return const [];
    }
  }

  static Map<String, double> _decodeInterest(String? raw) {
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final e in decoded.entries)
          if (e.value is num) e.key: (e.value as num).toDouble(),
      };
    } on FormatException {
      return const {};
    }
  }
}
