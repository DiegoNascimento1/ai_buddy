/// Interpreta as datas encontradas em feeds e devolve sempre UTC.
///
/// - Atom: ISO-8601 (`2026-06-18T10:00:00-03:00`).
/// - RSS: RFC-822/1123, com ou sem dia da semana, ano com 2 ou 4 dígitos,
///   segundos opcionais e fuso numérico (`-0300`) ou nomeado (`GMT`, `EST`…).
abstract final class FeedDateParser {
  static const _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Fusos nomeados do RFC-822, em minutos.
  static const _zones = {
    'UT': 0,
    'UTC': 0,
    'GMT': 0,
    'Z': 0,
    'EST': -300,
    'EDT': -240,
    'CST': -360,
    'CDT': -300,
    'MST': -420,
    'MDT': -360,
    'PST': -480,
    'PDT': -420,
  };

  static final _rfc822 = RegExp(
    r'^(?:[A-Za-z]{3},?\s+)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{2,4})\s+'
    r'(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|[A-Za-z]{1,4})?$',
  );

  static DateTime? parse(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    final iso = DateTime.tryParse(s);
    if (iso != null) return iso.toUtc();

    final m = _rfc822.firstMatch(s);
    if (m == null) return null;
    final month = _months[m.group(2)!.toLowerCase()];
    if (month == null) return null;
    var year = int.parse(m.group(3)!);
    if (year < 100) year += year < 50 ? 2000 : 1900;
    final offset = _offsetMinutes(m.group(7));
    if (offset == null) return null;

    final asIfUtc = DateTime.utc(
      year,
      month,
      int.parse(m.group(1)!),
      int.parse(m.group(4)!),
      int.parse(m.group(5)!),
      int.parse(m.group(6) ?? '0'),
    );
    // "10:00 -0300" é 13:00 UTC: subtrai o deslocamento do fuso.
    return asIfUtc.subtract(Duration(minutes: offset));
  }

  static int? _offsetMinutes(String? zone) {
    if (zone == null) return 0;
    if (zone.startsWith('+') || zone.startsWith('-')) {
      final sign = zone.startsWith('-') ? -1 : 1;
      final hh = int.parse(zone.substring(1, 3));
      final mm = int.parse(zone.substring(3, 5));
      return sign * (hh * 60 + mm);
    }
    return _zones[zone.toUpperCase()];
  }
}
