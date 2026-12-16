import 'custom_feed.dart';
import 'day_entry.dart';

/// Preferências e dados locais do usuário.
///
/// Imutável: toda alteração gera uma nova instância via [copyWith]. As
/// coleções são expostas como não-modificáveis, então nenhuma camada consegue
/// mudar o estado "por baixo" do controller que é dono dele.
class BuddyConfig {
  BuddyConfig({
    this.tipsEnabled = true,
    this.muted = false,
    this.tipIntervalHours = defaultTipIntervalHours,
    this.dailyTip = false,
    this.onboarded = false,
    this.dayLogEnabled = false,
    List<CustomFeed> customFeeds = const [],
    Set<String> disabledTabs = const {},
    Set<String> disabledTipCats = const {},
    Set<String> enabledProviders = const {},
    List<String> customTips = const [],
    Map<String, double> interest = const {},
    List<DayEntry> dayLog = const [],
  }) : customFeeds = List.unmodifiable(customFeeds),
       disabledTabs = Set.unmodifiable(disabledTabs),
       disabledTipCats = Set.unmodifiable(disabledTipCats),
       enabledProviders = Set.unmodifiable(enabledProviders),
       customTips = List.unmodifiable(customTips),
       interest = Map.unmodifiable(interest),
       dayLog = List.unmodifiable(dayLog);

  static const defaultTipIntervalHours = 24;

  /// Faixa aceita para o intervalo das dicas automáticas (1 h … 24 dias).
  /// O teto fica abaixo de 2^31-1 ms (~596 h), limite dos timers do navegador:
  /// acima disso a web dispararia o timer imediatamente, em loop.
  static const minTipIntervalHours = 1;
  static const maxTipIntervalHours = 24 * 24;

  /// Dicas automáticas ligadas.
  final bool tipsEnabled;

  /// "Modo silencioso": pausa as dicas espontâneas.
  final bool muted;

  /// Intervalo das dicas automáticas, em horas.
  final int tipIntervalHours;

  /// "Dica do dia": a mesma dica o dia todo.
  final bool dailyTip;

  /// Já passou pela tela de boas-vindas.
  final bool onboarded;

  /// "Diário do dia" habilitado (opt-in).
  final bool dayLogEnabled;

  final List<CustomFeed> customFeeds;

  /// Ids de temas de notícia desligados (padrão: todos ligados).
  final Set<String> disabledTabs;

  /// Categorias de dica desligadas.
  final Set<String> disabledTipCats;

  /// Ids de veículos ligados (padrão: nenhum).
  final Set<String> enabledProviders;

  /// Dicas escritas pelo usuário.
  final List<String> customTips;

  /// Perfil de interesse: categoria de dica -> score.
  final Map<String, double> interest;

  final List<DayEntry> dayLog;

  /// Intervalo efetivo, sempre dentro da faixa aceita.
  int get effectiveTipIntervalHours => tipIntervalHours.clamp(minTipIntervalHours, maxTipIntervalHours);

  /// As dicas automáticas devem rodar?
  bool get autoTipsActive => tipsEnabled && !muted;

  BuddyConfig copyWith({
    bool? tipsEnabled,
    bool? muted,
    int? tipIntervalHours,
    bool? dailyTip,
    bool? onboarded,
    bool? dayLogEnabled,
    List<CustomFeed>? customFeeds,
    Set<String>? disabledTabs,
    Set<String>? disabledTipCats,
    Set<String>? enabledProviders,
    List<String>? customTips,
    Map<String, double>? interest,
    List<DayEntry>? dayLog,
  }) {
    return BuddyConfig(
      tipsEnabled: tipsEnabled ?? this.tipsEnabled,
      muted: muted ?? this.muted,
      tipIntervalHours: tipIntervalHours ?? this.tipIntervalHours,
      dailyTip: dailyTip ?? this.dailyTip,
      onboarded: onboarded ?? this.onboarded,
      dayLogEnabled: dayLogEnabled ?? this.dayLogEnabled,
      customFeeds: customFeeds ?? this.customFeeds,
      disabledTabs: disabledTabs ?? this.disabledTabs,
      disabledTipCats: disabledTipCats ?? this.disabledTipCats,
      enabledProviders: enabledProviders ?? this.enabledProviders,
      customTips: customTips ?? this.customTips,
      interest: interest ?? this.interest,
      dayLog: dayLog ?? this.dayLog,
    );
  }
}

/// Liga/desliga [value] num conjunto, devolvendo um novo conjunto.
Set<String> toggleIn(Set<String> set, String value) =>
    set.contains(value) ? ({...set}..remove(value)) : {...set, value};
