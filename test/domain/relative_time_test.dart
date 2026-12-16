import 'package:ai_buddy/domain/services/relative_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 6, 30, 12);

  group('RelativeTime.format', () {
    test('data nula vira vazio', () => expect(RelativeTime.format(null, now: now), ''));

    test('recente ou no futuro vira "agora"', () {
      expect(RelativeTime.format(now.subtract(const Duration(seconds: 30)), now: now), 'agora');
      expect(RelativeTime.format(now.add(const Duration(hours: 2)), now: now), 'agora');
    });

    test('minutos e horas arredondam para baixo', () {
      expect(RelativeTime.format(now.subtract(const Duration(minutes: 5, seconds: 50)), now: now), 'há 5 min');
      expect(RelativeTime.format(now.subtract(const Duration(hours: 23, minutes: 59)), now: now), 'há 23 h');
    });

    test('mais de um dia vira dd/mm', () {
      expect(RelativeTime.format(now.subtract(const Duration(days: 3)), now: now), matches(r'^\d{2}/\d{2}$'));
    });
  });
}
