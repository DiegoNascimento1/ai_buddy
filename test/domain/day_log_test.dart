import 'package:ai_buddy/domain/entities/day_entry.dart';
import 'package:ai_buddy/domain/services/day_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 6, 30, 9, 5);

  group('DayLog', () {
    test('chaves de data e hora', () {
      expect(DayLog.dateKey(now), '2026-06-30');
      expect(DayLog.timeKey(now), '09:05');
      expect(DayLog.dateLabel(now), '30/06/2026');
    });

    test('add registra no dia/hora e ignora texto vazio', () {
      final log = DayLog.add(const [], '  Standup  ', now);
      expect(log, [const DayEntry('2026-06-30', '09:05', 'Standup')]);
      expect(DayLog.add(log, '   ', now), same(log));
    });

    test('add descarta o que passou da retenção', () {
      const old = DayEntry('2026-05-01', '10:00', 'velho');
      const recent = DayEntry('2026-06-20', '10:00', 'recente');
      final log = DayLog.add(const [old, recent], 'novo', now);
      expect(log.map((e) => e.text), ['recente', 'novo']);
    });

    test('entriesOn filtra o dia e remove tira uma ocorrência', () {
      const a = DayEntry('2026-06-30', '09:00', 'a');
      const b = DayEntry('2026-06-29', '09:00', 'b');
      expect(DayLog.entriesOn(const [a, b], now), [a]);
      expect(DayLog.remove(const [a, b, a], a), [b, a]);
    });

    test('buildReport gera Markdown', () {
      final md = DayLog.buildReport('30/06/2026', const [
        DayEntry('2026-06-30', '09:15', 'Standup'),
        DayEntry('2026-06-30', '14:00', 'PR review'),
      ]);
      expect(md, contains('# Relatório — 30/06/2026'));
      expect(md, contains('- 09:15 — Standup'));
      expect(md, contains('- 14:00 — PR review'));
      expect(DayLog.buildReport('x', const []), contains('_Nada registrado._'));
    });
  });
}
