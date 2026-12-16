import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/custom_feed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BuddyConfig', () {
    test('defaults', () {
      final c = BuddyConfig();
      expect(c.tipsEnabled, isTrue);
      expect(c.muted, isFalse);
      expect(c.tipIntervalHours, 24);
      expect(c.disabledTabs, isEmpty);
      expect(c.enabledProviders, isEmpty);
      expect(c.autoTipsActive, isTrue);
    });

    test('coleções são imutáveis', () {
      final c = BuddyConfig(customTips: ['a']);
      expect(() => c.customTips.add('b'), throwsUnsupportedError);
      expect(() => c.disabledTabs.add('x'), throwsUnsupportedError);
      expect(() => c.interest['x'] = 1, throwsUnsupportedError);
    });

    test('mudar a lista de origem não altera a config', () {
      final source = [const CustomFeed('A', 'https://a.com')];
      final c = BuddyConfig(customFeeds: source);
      source.add(const CustomFeed('B', 'https://b.com'));
      expect(c.customFeeds, hasLength(1));
    });

    test('copyWith troca só o que foi pedido', () {
      final c = BuddyConfig(muted: true, customTips: ['x']);
      final d = c.copyWith(tipIntervalHours: 6);
      expect(d.tipIntervalHours, 6);
      expect(d.muted, isTrue);
      expect(d.customTips, ['x']);
    });

    test('intervalo efetivo fica na faixa 1h..24 dias', () {
      expect(BuddyConfig(tipIntervalHours: 0).effectiveTipIntervalHours, 1);
      expect(BuddyConfig(tipIntervalHours: 99999).effectiveTipIntervalHours, 24 * 24);
    });

    test('teto do intervalo cabe no limite de timer do navegador (2^31-1 ms)', () {
      const maxMs = BuddyConfig.maxTipIntervalHours * Duration.millisecondsPerHour;
      expect(maxMs, lessThanOrEqualTo(0x7fffffff));
    });

    test('dicas automáticas param quando silenciado ou desligado', () {
      expect(BuddyConfig(muted: true).autoTipsActive, isFalse);
      expect(BuddyConfig(tipsEnabled: false).autoTipsActive, isFalse);
    });
  });

  test('toggleIn liga e desliga sem mutar o original', () {
    const original = {'a'};
    expect(toggleIn(original, 'b'), {'a', 'b'});
    expect(toggleIn(original, 'a'), isEmpty);
    expect(original, {'a'});
  });

  test('CustomFeed.sourceId é estável pela URL', () {
    expect(const CustomFeed('X', 'https://x.com/rss').sourceId, 'custom:https://x.com/rss');
  });
}
