/// Formata datas de notícia como "agora" / "há 5 min" / "há 3 h" / "dd/mm".
abstract final class RelativeTime {
  static String format(DateTime? date, {required DateTime now}) {
    if (date == null) return '';
    final secs = now.toUtc().difference(date.toUtc()).inSeconds;
    if (secs < 60) return 'agora'; // inclui datas no futuro (relógio do feed adiantado)
    if (secs < 3600) return 'há ${secs ~/ 60} min';
    if (secs < 86400) return 'há ${secs ~/ 3600} h';
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}';
  }
}
