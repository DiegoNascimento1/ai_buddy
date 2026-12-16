import 'dart:math' as math;

import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/tip.dart';
import 'package:ai_buddy/domain/services/tip_selector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fakes.dart';

void main() {
  const catalog = [Tip('Git', 'g1'), Tip('Git', 'g2'), Tip('SQL', 's1')];

  TipSelector selector({DateTime? now, int seed = 1}) =>
      TipSelector(catalog: catalog, clock: FixedClock(now ?? DateTime(2026, 6, 30, 10)), random: math.Random(seed));

  group('poolFor', () {
    test('remove categorias desligadas e inclui dicas próprias', () {
      final pool = selector().poolFor(BuddyConfig(disabledTipCats: {'Git'}, customTips: ['minha']));
      expect(pool, [const Tip('SQL', 's1'), const Tip(Tip.customCategory, 'minha')]);
    });

    test('se tudo estiver desligado, volta ao catálogo inteiro', () {
      final pool = selector().poolFor(BuddyConfig(disabledTipCats: {'Git', 'SQL'}));
      expect(pool, catalog);
    });
  });

  group('next', () {
    test('não repete a dica anterior quando há alternativas', () {
      final s = selector();
      final cfg = BuddyConfig();
      var previous = s.next(cfg);
      for (var i = 0; i < 50; i++) {
        final tip = s.next(cfg, previous: previous);
        expect(tip, isNot(previous));
        previous = tip;
      }
    });

    test('pondera pelo interesse: categoria muito curtida aparece mais', () {
      final s = selector(seed: 7);
      final cfg = BuddyConfig(interest: {'SQL': 10, 'Git': -5});
      var sql = 0;
      for (var i = 0; i < 400; i++) {
        if (s.next(cfg).category == 'SQL') sql++;
      }
      // pesos: SQL = 11, Git = 0.25 x 2 => SQL ~95%
      expect(sql, greaterThan(340));
    });

    test('dica do dia é a mesma ao longo do dia local', () {
      final cfg = BuddyConfig(dailyTip: true);
      final morning = selector(now: DateTime(2026, 6, 30, 0, 5), seed: 1).next(cfg);
      final night = selector(now: DateTime(2026, 6, 30, 23, 55), seed: 99).next(cfg);
      expect(night, morning);
    });

    test('dica do dia não muda quando o perfil de interesse muda no mesmo dia', () {
      final s = selector(now: DateTime(2026, 6, 30, 9));
      final before = s.next(BuddyConfig(dailyTip: true));
      for (final interest in [
        {'Git': 10.0},
        {'SQL': 10.0},
        {'Git': -5.0, 'SQL': -5.0},
      ]) {
        expect(s.next(BuddyConfig(dailyTip: true, interest: interest)), before);
      }
    });
  });

  group('dayIndex', () {
    test('muda exatamente à meia-noite local', () {
      final lateNight = TipSelector.dayIndex(DateTime(2026, 6, 30, 23, 59));
      final afterMidnight = TipSelector.dayIndex(DateTime(2026, 7, 1, 0, 1));
      expect(afterMidnight, lateNight + 1);
    });

    test('mesmo dia local => mesmo índice', () {
      expect(TipSelector.dayIndex(DateTime(2026, 6, 30)), TipSelector.dayIndex(DateTime(2026, 6, 30, 21, 30)));
    });
  });
}
