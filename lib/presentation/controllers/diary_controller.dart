import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/time/clock.dart';
import '../../domain/entities/day_entry.dart';
import '../../domain/ports/clipboard_service.dart';
import '../../domain/services/day_log.dart';
import 'config_controller.dart';
import 'dispose_safe_notifier.dart';

/// "Diário do dia": anotações locais e relatório em Markdown.
class DiaryController extends ChangeNotifier with DisposeSafeNotifier {
  DiaryController({required this._config, required this._clipboard, this._clock = const SystemClock()});

  final ConfigController _config;
  final ClipboardService _clipboard;
  final Clock _clock;

  bool _reportCopied = false;
  Timer? _copiedReset;

  /// Feedback transitório depois de copiar o relatório.
  bool get reportCopied => _reportCopied;

  List<DayEntry> get todayEntries => DayLog.entriesOn(_config.config.dayLog, _clock.now());

  void add(String text) {
    final now = _clock.now();
    _config.update((c) {
      final next = DayLog.add(c.dayLog, text, now);
      return identical(next, c.dayLog) ? c : c.copyWith(dayLog: next);
    });
  }

  void remove(DayEntry entry) => _config.update((c) => c.copyWith(dayLog: DayLog.remove(c.dayLog, entry)));

  Future<void> copyReport() async {
    final now = _clock.now();
    await _clipboard.copy(DayLog.buildReport(DayLog.dateLabel(now), todayEntries));
    if (isDisposed) return;
    _reportCopied = true;
    notifyListeners();
    _copiedReset?.cancel();
    _copiedReset = Timer(const Duration(seconds: 2), () {
      _reportCopied = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _copiedReset?.cancel();
    super.dispose();
  }
}
