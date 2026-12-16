import 'package:ai_buddy/data/config/shared_prefs_config_repository.dart';
import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/custom_feed.dart';
import 'package:ai_buddy/domain/entities/day_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('load() retorna defaults quando não há nada salvo', () async {
    final cfg = await SharedPrefsConfigRepository().load();
    expect(cfg.tipsEnabled, isTrue);
    expect(cfg.muted, isFalse);
    expect(cfg.customFeeds, isEmpty);
    expect(cfg.tipIntervalHours, 24);
    expect(cfg.disabledTabs, isEmpty);
    expect(cfg.enabledProviders, isEmpty);
  });

  test('save()/load() preserva todos os campos', () async {
    final repo = SharedPrefsConfigRepository();
    await repo.save(
      BuddyConfig(
        tipsEnabled: false,
        muted: true,
        tipIntervalHours: 6,
        disabledTabs: {'brasil', 'esportes'},
        disabledTipCats: {'PIX'},
        enabledProviders: {'g1', 'uol'},
        customTips: ['Minha dica 1', 'Outra dica'],
        interest: {'Git': 3.0, 'PIX': -1.5},
        dailyTip: true,
        onboarded: true,
        dayLogEnabled: true,
        dayLog: [const DayEntry('2026-06-30', '09:15', 'Standup')],
        customFeeds: [const CustomFeed('Notícias X', 'https://x.com/rss')],
      ),
    );

    final loaded = await repo.load();
    expect(loaded.tipsEnabled, isFalse);
    expect(loaded.muted, isTrue);
    expect(loaded.tipIntervalHours, 6);
    expect(loaded.dailyTip, isTrue);
    expect(loaded.onboarded, isTrue);
    expect(loaded.disabledTabs, {'brasil', 'esportes'});
    expect(loaded.disabledTipCats, {'PIX'});
    expect(loaded.enabledProviders, {'g1', 'uol'});
    expect(loaded.customTips, ['Minha dica 1', 'Outra dica']);
    expect(loaded.interest, {'Git': 3.0, 'PIX': -1.5});
    expect(loaded.dayLogEnabled, isTrue);
    expect(loaded.dayLog, [const DayEntry('2026-06-30', '09:15', 'Standup')]);
    expect(loaded.customFeeds, [const CustomFeed('Notícias X', 'https://x.com/rss')]);
  });

  test('mantém compatibilidade com as chaves/formatos já gravados', () async {
    SharedPreferences.setMockInitialValues({
      'customFeeds': '[{"label":"Dev","url":"https://dev.to/feed"}]',
      'dayLog': '[{"d":"2026-06-30","t":"09:15","x":"Standup"}]',
      'interest': '{"Git":2}',
    });
    final cfg = await SharedPrefsConfigRepository().load();
    expect(cfg.customFeeds, [const CustomFeed('Dev', 'https://dev.to/feed')]);
    expect(cfg.dayLog.single.text, 'Standup');
    expect(cfg.interest, {'Git': 2.0});
  });

  test('tolera JSON corrompido ou com tipos errados', () async {
    SharedPreferences.setMockInitialValues({
      'customFeeds': 'isso não é json',
      'dayLog': '{"não":"é lista"}',
      'interest': '{"Git":"alto","SQL":1}',
    });
    final cfg = await SharedPrefsConfigRepository().load();
    expect(cfg.customFeeds, isEmpty);
    expect(cfg.dayLog, isEmpty);
    expect(cfg.interest, {'SQL': 1.0});
  });

  test('chave com tipo errado volta ao padrão e item inválido é descartado', () async {
    SharedPreferences.setMockInitialValues({
      'tipsEnabled': 'sim',
      'muted': 1,
      'tipIntervalHours': 'seis',
      'disabledTabs': 'brasil',
      'customTips': 42,
      'dayLog': '[{"d":"2026-12-01","t":"10:00","x":5},{"d":"2026-12-01","t":"11:00","x":"ok"}]',
      'customFeeds': '[{"label":3,"url":"https://a.com/rss"},{"label":"Sem URL"},{"url":7}]',
    });
    final cfg = await SharedPrefsConfigRepository().load();
    expect(cfg.tipsEnabled, isTrue);
    expect(cfg.muted, isFalse);
    expect(cfg.tipIntervalHours, BuddyConfig.defaultTipIntervalHours);
    expect(cfg.disabledTabs, isEmpty);
    expect(cfg.customTips, isEmpty);
    expect(cfg.dayLog, [const DayEntry('2026-12-01', '11:00', 'ok')]);
    expect(cfg.customFeeds, [const CustomFeed('Feed', 'https://a.com/rss')]);
  });

  test('saves em sequência rápida terminam com o último estado', () async {
    final repo = SharedPrefsConfigRepository();
    await Future.wait([for (var i = 1; i <= 5; i++) repo.save(BuddyConfig(tipIntervalHours: i))]);
    expect((await repo.load()).tipIntervalHours, 5);
  });
}
