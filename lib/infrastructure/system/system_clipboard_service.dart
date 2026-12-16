import 'package:flutter/services.dart';

import '../../domain/ports/clipboard_service.dart';

class SystemClipboardService implements ClipboardService {
  const SystemClipboardService();

  @override
  Future<void> copy(String text) => Clipboard.setData(ClipboardData(text: text));
}
