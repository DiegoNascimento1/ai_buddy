import 'dart:math' as math;

import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/tip.dart';
import 'package:ai_buddy/domain/services/tip_selector.dart';
import 'package:ai_buddy/presentation/controllers/assistant_controller.dart';
import 'package:ai_buddy/presentation/controllers/config_controller.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fakes.dart';

void main() {
  const catalog = [Tip('Git', 'g1'), Tip('SQL', 's1')];

  late InMemoryConfigRepository repo;
  late ConfigController config;
  late RecordingWindowService window;
  late RecordingClipboard clipboard;
  late AssistantController assistant;

  Future<void> build(BuddyConfig initial) async {
    repo = InMemoryConfigRepository(initial);
    config = ConfigController(repo);
    await config.load();
    window = RecordingWindowService();
    clipboard = RecordingClipboard();
    assistant = AssistantController(
      config: config,
      tips: TipSelector(catalog: catalog, random: math.Random(1)),
      window: window,
      clipboard: clipboard,
      clock: FixedClock(DateTime(2026, 6, 30, 9)),
    );
  }

  test('1ª execução abre o onboarding; concluir semeia o perfil', () {
    fakeAsync((async) {
      build(BuddyConfig());
      async.flushMicrotasks();
      assistant.start();
      async.elapse(const Duration(seconds: 1));
      expect(assistant.panel, AssistantPanel.onboarding);

      assistant
        ..toggleOnboardingChoice('SQL')
        ..finishOnboarding();
      async.elapse(const Duration(seconds: 1));
      expect(config.config.onboarded, isTrue);
      expect(config.config.interest['SQL'], 3.0);
      expect(assistant.bubbleVisible, isTrue);
      assistant.dispose();
    });
  });

  test('saudação usa o período do dia e o balão some sozinho', () {
    fakeAsync((async) {
      build(BuddyConfig(onboarded: true));
      async.flushMicrotasks();
      assistant.start();
      async.elapse(const Duration(seconds: 1));
      expect(assistant.bubble!.label, startsWith('Bom dia'));
      expect(assistant.waveTick, 1);
      async.elapse(const Duration(seconds: 10));
      expect(assistant.bubbleVisible, isFalse);
      assistant.dispose();
    });
  });

  test('dica: 👍 ajusta o perfil da categoria e copiar usa o texto do balão', () async {
    await build(BuddyConfig(onboarded: true));
    assistant.showTip();
    final tip = assistant.bubble!.tip!;
    await assistant.copyBubble();
    expect(clipboard.last, tip.text);

    assistant.rateCurrentTip(liked: true);
    expect(config.config.interest[tip.category], 2.0);
    expect(assistant.bubble!.rateable, isFalse); // a resposta "Perfil" não é avaliável
    assistant.dispose();
  });

  test('tamanho da janela acompanha o conteúdo', () async {
    await build(BuddyConfig(onboarded: true));
    expect(assistant.windowSize, AssistantController.idleSize);
    assistant.toggleButtons();
    expect(window.sizes.last, AssistantController.expandedSize);
    assistant.togglePanel(AssistantPanel.settings);
    expect(window.sizes.last, AssistantController.panelSize);
    assistant
      ..closePanel()
      ..toggleButtons();
    expect(window.sizes.last, AssistantController.idleSize);
    assistant.dispose();
  });

  test('dicas automáticas seguem o intervalo e param ao silenciar', () {
    fakeAsync((async) {
      build(BuddyConfig(onboarded: true, tipIntervalHours: 1));
      async.flushMicrotasks();
      assistant.start();
      async.elapse(const Duration(seconds: 15)); // passa a saudação
      assistant.closeBubble();

      async.elapse(const Duration(hours: 1));
      expect(assistant.bubble?.rateable, isTrue, reason: 'deveria ter mostrado uma dica');

      assistant.closeBubble();
      config.update((c) => c.copyWith(muted: true));
      async.elapse(const Duration(hours: 3));
      expect(assistant.bubbleVisible, isFalse);
      assistant.dispose();
    });
  });

  test('desligar o diário fecha o painel do diário', () async {
    await build(BuddyConfig(onboarded: true, dayLogEnabled: true));
    assistant
      ..start()
      ..togglePanel(AssistantPanel.diary);
    config.update((c) => c.copyWith(dayLogEnabled: false));
    expect(assistant.panel, AssistantPanel.none);
    assistant.dispose();
  });

  test('dispose cancela timers pendentes', () {
    fakeAsync((async) {
      build(BuddyConfig(onboarded: true));
      async.flushMicrotasks();
      assistant
        ..start()
        ..dispose();
      expect(async.pendingTimers, isEmpty);
    });
  });
}
