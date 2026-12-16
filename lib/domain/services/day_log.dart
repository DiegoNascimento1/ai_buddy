import '../entities/day_entry.dart';

/// Regras do "diário do dia" (funções puras).
abstract final class DayLog {
  /// Por quantos dias as anotações ficam guardadas.
  static const retentionDays = 30;

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// `YYYY-MM-DD` da data local de [moment].
  static String dateKey(DateTime moment) =>
      '${moment.year.toString().padLeft(4, '0')}-${_two(moment.month)}-${_two(moment.day)}';

  /// `HH:MM` local de [moment].
  static String timeKey(DateTime moment) => '${_two(moment.hour)}:${_two(moment.minute)}';

  /// `DD/MM/YYYY` (rótulo do relatório).
  static String dateLabel(DateTime moment) => '${_two(moment.day)}/${_two(moment.month)}/${moment.year}';

  static List<DayEntry> entriesOn(List<DayEntry> log, DateTime day) {
    final key = dateKey(day);
    return [
      for (final e in log)
        if (e.date == key) e,
    ];
  }

  /// Acrescenta [text] em [now] e descarta o que passou da retenção.
  /// Texto vazio não muda nada.
  static List<DayEntry> add(List<DayEntry> log, String text, DateTime now) {
    final t = text.trim();
    if (t.isEmpty) return log;
    // Aritmética de calendário (não Duration): não erra um dia na troca de horário de verão.
    final cutoff = DateTime(now.year, now.month, now.day - retentionDays);
    return [
      for (final e in log)
        if (!(DateTime.tryParse(e.date)?.isBefore(cutoff) ?? false)) e,
      DayEntry(dateKey(now), timeKey(now), t),
    ];
  }

  /// Remove a primeira ocorrência de [entry].
  static List<DayEntry> remove(List<DayEntry> log, DayEntry entry) {
    final i = log.indexOf(entry);
    if (i < 0) return log;
    return [...log]..removeAt(i);
  }

  /// Relatório do dia em Markdown.
  static String buildReport(String dateLabel, List<DayEntry> entries) {
    final b = StringBuffer('# Relatório — $dateLabel\n\n');
    if (entries.isEmpty) {
      b.write('_Nada registrado._\n');
    } else {
      for (final e in entries) {
        b.write('- ${e.time} — ${e.text}\n');
      }
    }
    return b.toString();
  }
}
