// Teste de widget do app inteiro, com todas as dependências de plataforma
// trocadas por dublês (graças à injeção de dependência em AppDependencies).
import 'dart:math' as math;

import 'package:ai_buddy/app/app_dependencies.dart';
import 'package:ai_buddy/app/buddy_app.dart';
import 'package:ai_buddy/core/platform/platform_info.dart';
import 'package:ai_buddy/data/catalogs/tips_catalog.dart';
import 'package:ai_buddy/domain/entities/buddy_config.dart';
import 'package:ai_buddy/domain/entities/news.dart';
import 'package:ai_buddy/domain/services/tip_selector.dart';
import 'package:ai_buddy/presentation/mascot/mascot_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fakes.dart';

void main() {
  late InMemoryConfigRepository configRepo;
  late ControlledNewsRepository newsRepo;
  late RecordingWindowService window;

  AppDependencies deps() {
    final clock = FixedClock(DateTime(2026, 6, 30, 15));
    return AppDependencies(
      platform: const PlatformInfo(),
      clock: clock,
      configRepository: configRepo,
      newsRepository: newsRepo,
      windowService: window,
      overlayService: FakeOverlayService(isSupported: false),
      linkLauncher: RecordingLinkLauncher(),
      clipboard: RecordingClipboard(),
      tipSelector: TipSelector(catalog: kTipCatalog, clock: clock, random: math.Random(3)),
      tipCategories: tipCategoriesOf(kTipCatalog),
    );
  }

  setUp(() {
    configRepo = InMemoryConfigRepository(BuddyConfig(onboarded: true));
    newsRepo = ControlledNewsRepository();
    window = RecordingWindowService();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BuddyApp(dependencies: deps(), floating: false));
    await tester.pump(const Duration(seconds: 2)); // carrega config + saudação
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  testWidgets('saúda, mostra dica ao tocar no mascote e abre as notícias', (tester) async {
    await pumpApp(tester);
    expect(find.textContaining('BOA TARDE'), findsOneWidget);

    await tester.tap(find.byType(MascotView));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Útil?'), findsOneWidget);

    // Duplo toque abre a barra; "Notícias" abre o painel e busca a aba ativa.
    await tester.tap(find.byType(MascotView));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byType(MascotView));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Notícias'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Notícias'), findsWidgets);
    expect(newsRepo.requested, isNotEmpty);

    newsRepo.complete(newsRepo.requested.last, const [NewsItem(title: 'Manchete de teste', link: 'https://n.com')]);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Manchete de teste'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('1ª execução mostra o onboarding', (tester) async {
    configRepo = InMemoryConfigRepository(BuddyConfig());
    await pumpApp(tester);
    expect(find.text('Bem-vindo!'), findsOneWidget);
    await tester.tap(find.text('Começar'));
    await tester.pump(const Duration(seconds: 1));
    expect(configRepo.stored.onboarded, isTrue);
    await unmount(tester);
  });
}
