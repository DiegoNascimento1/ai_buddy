import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/custom_feed.dart';
import 'package:ai_buddy/presentation/controllers/config_controller.dart';
import 'package:ai_buddy/presentation/controllers/diary_controller.dart';
import 'package:ai_buddy/presentation/controllers/settings_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fakes.dart';

void main() {
  late InMemoryConfigRepository repo;
  late ConfigController config;
  late RecordingClipboard clipboard;

  setUp(() async {
    repo = InMemoryConfigRepository();
    config = ConfigController(repo);
    await config.load();
    clipboard = RecordingClipboard();
  });

  group('SettingsController', () {
    late FakeOverlayService overlay;
    late SettingsController settings;

    setUp(() {
      overlay = FakeOverlayService();
      settings = SettingsController(config: config, overlay: overlay, clipboard: clipboard);
    });

    test('addFeed valida a URL, usa o host como rótulo e não duplica', () {
      expect(settings.addFeed('javascript:alert(1)'), isFalse);
      expect(settings.addFeed('https://www.exemplo.com/feed'), isTrue);
      expect(settings.addFeed('https://www.exemplo.com/feed'), isFalse);
      expect(config.config.customFeeds, [const CustomFeed('exemplo.com', 'https://www.exemplo.com/feed')]);
    });

    test('importOpml não duplica URLs existentes', () {
      settings.addFeed('https://a.com/rss');
      final added = settings.importOpml(
        '<opml><body>'
        '<outline text="A" xmlUrl="https://a.com/rss"/>'
        '<outline text="B" xmlUrl="https://b.com/rss"/>'
        '</body></opml>',
      );
      expect(added, 1);
      expect(config.config.customFeeds.map((f) => f.url), ['https://a.com/rss', 'https://b.com/rss']);
    });

    test('exportOpml inclui veículos ligados e copia', () async {
      settings
        ..toggleProvider('g1')
        ..addFeed('https://a.com/rss');
      final opml = await settings.exportOpml();
      expect(opml, contains('https://g1.globo.com/rss/g1/'));
      expect(opml, contains('https://a.com/rss'));
      expect(clipboard.last, opml);
    });

    test('toggles e dicas próprias persistem', () {
      settings
        ..toggleTopic('brasil')
        ..toggleTipCategory('Git')
        ..setTipInterval(6)
        ..addCustomTip('  beba água  ')
        ..addCustomTip('   ');
      expect(config.config.disabledTabs, {'brasil'});
      expect(config.config.disabledTipCats, {'Git'});
      expect(config.config.tipIntervalHours, 6);
      expect(config.config.customTips, ['beba água']);
      expect(repo.stored.customTips, ['beba água']);
      settings.removeCustomTip(0);
      expect(config.config.customTips, isEmpty);
    });

    test('bolha: lê o estado real e trata permissão negada e erro da plataforma', () async {
      overlay.active = true;
      await settings.init();
      expect(settings.overlayOn, isTrue);

      await settings.setOverlay(false);
      expect(settings.overlayOn, isFalse);

      overlay.grantPermission = false;
      await settings.setOverlay(true);
      expect(settings.overlayOn, isFalse);

      overlay.throwOnShow = true;
      await settings.setOverlay(true);
      expect(settings.overlayOn, isFalse);
    });
  });

  group('DiaryController', () {
    test('anota no dia atual, remove e copia o relatório', () async {
      final clock = FixedClock(DateTime(2026, 6, 30, 14, 7));
      final diary = DiaryController(config: config, clipboard: clipboard, clock: clock);
      config.update((c) => c.copyWith(dayLogEnabled: true));

      diary
        ..add('PR review')
        ..add('');
      expect(diary.todayEntries.single.time, '14:07');

      await diary.copyReport();
      expect(clipboard.last, contains('# Relatório — 30/06/2026'));
      expect(clipboard.last, contains('- 14:07 — PR review'));
      expect(diary.reportCopied, isTrue);

      diary.remove(diary.todayEntries.single);
      expect(diary.todayEntries, isEmpty);
      diary.dispose();
    });

    test('copiar o relatório e descartar antes de terminar não lança nem agenda timer', () async {
      final diary = DiaryController(config: config, clipboard: clipboard);
      final copying = diary.copyReport();
      diary.dispose();
      await copying;
      expect(diary.reportCopied, isFalse);
    });
  });

  group('ConfigController', () {
    test('se a leitura falhar, segue com os padrões e não sobrescreve o disco', () async {
      final failing = InMemoryConfigRepository(BuddyConfig(muted: true))..failLoad = true;
      final controller = ConfigController(failing);
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      await controller.load();
      controller.update((c) => c.copyWith(tipsEnabled: false));

      expect(errors, hasLength(1));
      expect(controller.config.tipsEnabled, isFalse); // a sessão continua funcionando
      expect(failing.saves, 0);
      expect(failing.stored.muted, isTrue); // dado original intacto
    });
  });

  test('BuddyConfig salvo reflete a última alteração', () {
    config.update((c) => c.copyWith(muted: true));
    expect(repo.stored.muted, isTrue);
    expect(repo.saves, 1);
    expect(config.config, isA<BuddyConfig>());
  });
}
