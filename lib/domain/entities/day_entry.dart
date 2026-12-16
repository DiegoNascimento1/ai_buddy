/// Uma anotação do "diário do dia".
class DayEntry {
  const DayEntry(this.date, this.time, this.text);

  /// Data local no formato `YYYY-MM-DD`.
  final String date;

  /// Hora local no formato `HH:MM`.
  final String time;

  final String text;

  @override
  bool operator ==(Object other) => other is DayEntry && other.date == date && other.time == time && other.text == text;

  @override
  int get hashCode => Object.hash(date, time, text);
}
