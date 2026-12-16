import 'dart:math' as math;

import '../../core/time/clock.dart';
import '../entities/buddy_config.dart';
import '../entities/tip.dart';
import 'interest_profile.dart';

/// Escolhe qual dica mostrar, respeitando as preferências do usuário.
///
/// Regras:
/// - categorias desligadas saem do sorteio; dicas do usuário sempre entram;
/// - se nada sobrar, usa o catálogo inteiro (nunca fica sem dica);
/// - o sorteio é ponderado pelo perfil de interesse ([InterestProfile.weightOf]);
/// - "dica do dia" é determinística pelo dia local (muda à meia-noite local) e
///   não usa os pesos: avaliar uma dica ou abrir notícias não a troca no meio do dia;
/// - fora do modo diário, evita repetir a dica anterior.
class TipSelector {
  TipSelector({required List<Tip> catalog, this._clock = const SystemClock(), math.Random? random})
    : _catalog = List.unmodifiable(catalog),
      _random = random ?? math.Random();

  final List<Tip> _catalog;
  final Clock _clock;
  final math.Random _random;

  static const _maxRepeatRetries = 8;

  /// Dicas elegíveis para o sorteio, dado [config].
  List<Tip> poolFor(BuddyConfig config) {
    final pool = [
      for (final t in _catalog)
        if (!config.disabledTipCats.contains(t.category)) t,
      for (final text in config.customTips) Tip(Tip.customCategory, text),
    ];
    return pool.isEmpty ? _catalog : pool;
  }

  /// Próxima dica. [previous] é a dica mostrada por último (para não repetir).
  Tip next(BuddyConfig config, {Tip? previous}) {
    final pool = poolFor(config);
    if (config.dailyTip) {
      return pool[math.Random(dayIndex(_clock.now())).nextInt(pool.length)];
    }
    var tip = _weightedPick(pool, config.interest, _random);
    for (var i = 0; i < _maxRepeatRetries && pool.length > 1 && tip == previous; i++) {
      tip = _weightedPick(pool, config.interest, _random);
    }
    return tip;
  }

  /// Número do dia LOCAL de [moment] (dias desde 2024-01-01). Usa a data de
  /// calendário local, então muda à meia-noite local e não sofre com horário
  /// de verão.
  static int dayIndex(DateTime moment) {
    final local = moment.toLocal();
    return DateTime.utc(local.year, local.month, local.day).difference(DateTime.utc(2024)).inDays;
  }

  static Tip _weightedPick(List<Tip> pool, Map<String, double> interest, math.Random rnd) {
    final total = pool.fold<double>(0, (sum, t) => sum + InterestProfile.weightOf(interest, t.category));
    var r = rnd.nextDouble() * total;
    for (final t in pool) {
      r -= InterestProfile.weightOf(interest, t.category);
      if (r <= 0) return t;
    }
    return pool.last;
  }
}
