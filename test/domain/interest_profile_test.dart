import 'package:ai_buddy/domain/services/interest_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InterestProfile', () {
    test('rate aplica os deltas de 👍 e 👎', () {
      expect(InterestProfile.rate({}, 'Git', liked: true), {'Git': 2.0});
      expect(InterestProfile.rate({}, 'Git', liked: false), {'Git': -1.5});
    });

    test('score fica limitado à faixa', () {
      var m = <String, double>{};
      for (var i = 0; i < 20; i++) {
        m = InterestProfile.rate(m, 'Git', liked: true);
      }
      expect(m['Git'], InterestProfile.maxScore);
      for (var i = 0; i < 40; i++) {
        m = InterestProfile.rate(m, 'Git', liked: false);
      }
      expect(m['Git'], InterestProfile.minScore);
    });

    test('peso tem piso e cresce com o interesse', () {
      expect(InterestProfile.weightOf({}, 'X'), 1.0);
      expect(InterestProfile.weightOf({'X': -5}, 'X'), InterestProfile.minWeight);
      expect(InterestProfile.weightOf({'X': 3}, 'X'), 4.0);
    });

    test('abrir notícia de um tema reforça as categorias relacionadas', () {
      final m = InterestProfile.learnFromNewsTopic({}, 'saude');
      expect(m, {'Saúde': 0.5, 'Pausa': 0.5});
      expect(InterestProfile.learnFromNewsTopic({'a': 1}, 'tema-desconhecido'), {'a': 1});
    });

    test('seed do onboarding e ranking', () {
      final m = InterestProfile.seed({'Git': -1}, ['SQL', 'PIX']);
      expect(m, {'Git': -1, 'SQL': 3.0, 'PIX': 3.0});
      final top = InterestProfile.ranking({...m, 'zero': 0.01}, limit: 2);
      expect(top.map((e) => e.key), ['SQL', 'PIX']);
    });

    test('não muta o mapa recebido', () {
      final original = {'Git': 1.0};
      InterestProfile.rate(original, 'Git', liked: true);
      expect(original, {'Git': 1.0});
    });
  });
}
