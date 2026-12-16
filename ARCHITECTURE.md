# Arquitetura do AI Buddy

Este documento é o **mapa da aplicação**: o que existe, onde fica, como as
partes conversam e quais regras não podem ser quebradas. Ele serve para
explicar o app a alguém novo e como guia obrigatório para qualquer mudança —
leia as seções [Regras invariantes](#9-regras-invariantes) e
[Como estender](#10-como-estender) antes de abrir um PR.

> Decisões e seus porquês estão registrados em [`docs/adr/`](docs/adr/README.md).

---

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Contexto do sistema](#2-contexto-do-sistema)
3. [Camadas e regra de dependência](#3-camadas-e-regra-de-dependência)
4. [Mapa de diretórios](#4-mapa-de-diretórios)
5. [Componentes](#5-componentes)
6. [Fluxos principais](#6-fluxos-principais)
7. [Estado e persistência](#7-estado-e-persistência)
8. [Segurança](#8-segurança)
9. [Regras invariantes](#9-regras-invariantes)
10. [Como estender](#10-como-estender)
11. [Estratégia de testes](#11-estratégia-de-testes)
12. [Build, CI e entrega](#12-build-ci-e-entrega)
13. [Limitações conhecidas](#13-limitações-conhecidas)
14. [Glossário](#14-glossário)

---

## 1. Visão geral

O AI Buddy é um assistente flutuante: um mascote animado que fica sempre no
topo da tela e mostra **dicas** (de um catálogo + escritas pelo usuário) e
**notícias** (RSS do Google Notícias, veículos e feeds próprios). Ele aprende
um **perfil de interesse** com 👍/👎 e com as notícias abertas, e tem um
**diário do dia** opcional que gera um relatório em Markdown.

Um único código Dart/Flutter roda em:

| Plataforma | Forma | Implementação específica |
|---|---|---|
| Windows / macOS / Linux | Janela transparente, sem moldura, sempre no topo | `DesktopWindowService` (`window_manager` + `screen_retriever`) |
| Android | App + bolha sobre outros apps | `AndroidOverlayService` (`flutter_overlay_window`) + entry point `overlayMain` |
| iOS | App normal (a Apple não permite overlay) | implementações no-op |
| Web | App no navegador | no-op + proxy CORS para os feeds |

Princípios que guiam o código:

- **SOLID** e **arquitetura em camadas com ports & adapters**: regras de negócio
  não conhecem Flutter, rede, disco nem plataforma.
- **Imutabilidade** do estado de configuração, com **um único dono**.
- **Injeção de dependência manual** numa raiz de composição — sem service
  locator nem pacotes de DI.
- **Segurança por padrão**: tudo que vem de fora (feeds, OPML) é não confiável.
- **Testável**: tudo que depende de tempo, aleatoriedade ou plataforma é injetado.

---

## 2. Contexto do sistema

```mermaid
flowchart LR
    user([Usuário])
    subgraph device[Dispositivo do usuário]
        app[AI Buddy<br/>Flutter]
        prefs[(shared_preferences<br/>config local)]
        os[[Sistema operacional<br/>janela · bolha · navegador · clipboard]]
    end
    gnews[(Google Notícias<br/>RSS)]
    vendors[(Veículos e feeds<br/>do usuário · RSS/Atom)]
    proxy[(Proxy CORS<br/>só na web)]

    user <--> app
    app <--> prefs
    app <--> os
    app -- HTTPS GET --> gnews
    app -- HTTP(S) GET --> vendors
    app -. web .-> proxy -.-> gnews & vendors
```

- **Não há backend próprio** nem contas: todos os dados ficam no aparelho.
- O único tráfego de saída é o download dos feeds (e, na web, via proxy).
- As fontes tipográficas vão embutidas no app: nada é baixado em tempo de execução.

---

## 3. Camadas e regra de dependência

```mermaid
flowchart TB
    subgraph app_layer[app/ — raiz de composição]
        main[main.dart]
        deps[AppDependencies]
        buddy[BuddyApp]
    end
    subgraph presentation[presentation/ — UI e estado de tela]
        controllers[Controllers<br/>ChangeNotifier]
        widgets[Widgets · painéis · mascote]
    end
    subgraph domain[domain/ — regras puras]
        entities[Entidades imutáveis]
        services[Serviços de domínio]
        ports[Ports — interfaces]
    end
    subgraph data[data/ — dados e formatos]
        repos[Repositórios<br/>HTTP · shared_preferences]
        parsers[Parsers RSS/Atom/OPML]
        catalogs[Catálogos estáticos]
    end
    subgraph infra[infrastructure/ — adaptadores de plataforma]
        adapters[Janela · bolha · links · clipboard]
    end
    core[core/ — utilitários transversais<br/>Clock · PlatformInfo · UrlPolicy]

    main --> deps & buddy
    deps --> repos & adapters & services
    buddy --> controllers
    widgets --> controllers
    controllers --> services & ports & entities
    controllers -. catálogos/codecs puros .-> catalogs & parsers
    repos -. implementa .-> ports
    adapters -. implementa .-> ports
    repos --> parsers
    services --> entities
    domain --> core
    data --> core
    infra --> core
```

**Regra de dependência** (verificada automaticamente por `test/architecture_test.dart`,
que falha o CI se algum import violar a tabela):

| Camada | Pode importar | Nunca importa |
|---|---|---|
| `core/` | Dart/Flutter foundation | qualquer outra camada do app |
| `domain/` | `core/`, `dart:*` (`dart:ui` só para `Size` no port de janela) | Flutter widgets, pacotes de I/O, `data/`, `infrastructure/`, `presentation/` |
| `data/` | `domain/`, `core/`, pacotes de dados (`http`, `xml`, `shared_preferences`) | `presentation/`, `infrastructure/` |
| `infrastructure/` | `domain/`, `core/`, plugins de plataforma | `presentation/`, `data/` |
| `presentation/` | `domain/`, `core/`; de `data/` **apenas** catálogos e codecs puros (sem I/O) | implementações concretas de ports (`data/*repository*`, `infrastructure/`) |
| `app/` + `main.dart` | tudo | — (é o único lugar que conhece classes concretas) |

### Como o SOLID aparece no código

| Princípio | Onde |
|---|---|
| **S** — responsabilidade única | Cada controller cuida de uma área (`AssistantController`, `NewsController`, `DiaryController`, `SettingsController`); `ConfigController` só guarda/persiste a config; parsing (`FeedParser`, `FeedDateParser`, `OpmlCodec`) separado do transporte (`HttpNewsRepository`). |
| **O** — aberto/fechado | Nova fonte de notícias = nova entrada em `NewsCatalog`; nova plataforma de janela = nova implementação de `WindowService`, sem tocar nos controllers. |
| **L** — substituição de Liskov | `NoopWindowService` e `NoopOverlayService` substituem as reais sem `if (plataforma)` espalhado; os dublês de teste também. |
| **I** — segregação de interfaces | Ports pequenos e específicos: `LinkLauncher`, `ClipboardService`, `OverlayService`, `WindowService`, `NewsRepository`, `ConfigRepository`. |
| **D** — inversão de dependência | Controllers recebem abstrações no construtor; só `AppDependencies.production()` instancia as concretas. |

---

## 4. Mapa de diretórios

```
lib/
├─ main.dart                         Entry points: main() (app) e overlayMain() (bolha Android)
├─ app/
│  ├─ app_dependencies.dart          Raiz de composição (DI): escolhe implementações por plataforma
│  └─ buddy_app.dart                 Widget raiz: cria/descarta controllers e monta o MaterialApp
├─ core/
│  ├─ platform/platform_info.dart    Detecção de plataforma + env vars (seguro na web/wasm)
│  ├─ platform/env_io.dart|env_stub  Leitura de env var por import condicional
│  ├─ security/url_policy.dart       Única regra de "URL aceitável" (http/https com host)
│  └─ time/clock.dart                Clock injetável (SystemClock em produção)
├─ domain/
│  ├─ entities/                      Tip, NewsItem, NewsSource, CustomFeed, DayEntry, BuddyConfig (imutáveis)
│  ├─ ports/                         Interfaces: ConfigRepository, NewsRepository, WindowService,
│  │                                 OverlayService, LinkLauncher, ClipboardService
│  └─ services/                      Regras puras: TipSelector, InterestProfile, DayLog, RelativeTime
├─ data/
│  ├─ catalogs/                      kTipCatalog (dicas) e NewsCatalog (temas, veículos, URLs)
│  ├─ config/                        SharedPrefsConfigRepository (chaves estáveis + JSON tolerante)
│  └─ news/                          HttpNewsRepository, FeedParser, FeedDateParser, OpmlCodec
├─ infrastructure/
│  ├─ window/                        DesktopWindowService, NoopWindowService, WindowGeometry (puro)
│  ├─ overlay/                       AndroidOverlayService, NoopOverlayService
│  └─ system/                        UrlLauncherLinkLauncher, SystemClipboardService
└─ presentation/
   ├─ assistant_surface.dart         Composição da tela (sem estado próprio)
   ├─ controllers/                   Config, Assistant, News, Diary, Settings (ChangeNotifier)
   │                                 + DisposeSafeNotifier (avisos seguros após dispose)
   ├─ panels/                        NewsPanel, SettingsPanel, OnboardingPanel, DiaryPanel
   ├─ widgets/                       Controles, PanelCard/Header, SpeechBubbleView, ActionToolbar
   ├─ mascot/                        MascotView (animação) + MascotPainter (desenho vetorial)
   ├─ overlay/overlay_app.dart       UI da bolha Android (engine separado)
   └─ theme/app_theme.dart           Cores, tipografia (fontes embutidas), sombras, ThemeData

test/                                Espelha lib/ (core, domain, data, infrastructure, presentation)
├─ fakes/fakes.dart                  Dublês de todos os ports
├─ architecture_test.dart           Falha se um import violar a regra de dependência (§3)
└─ widget_test.dart                  App inteiro com dublês
assets/                              icon.png (ícone) + fonts/ (Nunito e Inter, OFL)
docs/adr/                            Registros de decisão de arquitetura
android/ ios/ macos/ linux/ windows/ web/   Projetos nativos (já com os ajustes aplicados)
```

---

## 5. Componentes

### 5.1 Controllers (presentation)

| Controller | Responsabilidade | Depende de |
|---|---|---|
| `ConfigController` | Dono único do `BuddyConfig`. `update(fn)` aplica a mudança, notifica e salva. | `ConfigRepository` |
| `AssistantController` | Balão, mascote (fala/saudação), botões, painel aberto, dicas automáticas, onboarding, tamanho da janela. Observa `ConfigController` para reagendar dicas e fechar o diário. | `ConfigController`, `TipSelector`, `WindowService`, `ClipboardService`, `Clock` |
| `NewsController` | Abas (fontes), carregamento com proteção contra respostas fora de ordem, busca, abrir notícia (+ aprendizado do perfil). | `ConfigController`, `NewsRepository`, `LinkLauncher` |
| `DiaryController` | Anotações do dia e relatório copiado. | `ConfigController`, `ClipboardService`, `Clock` |
| `SettingsController` | Ações da tela de Configurações (toggles, feeds, OPML, dicas próprias, perfil) e estado da bolha. | `ConfigController`, `OverlayService`, `ClipboardService` |

Widgets **não** têm regra de negócio: leem estado dos controllers e chamam
métodos deles. `AssistantSurface` escuta todos os controllers via
`ListenableBuilder(Listenable.merge(...))`.

### 5.2 Ports e implementações

| Port (`domain/ports`) | Produção | Outras plataformas | Teste (`test/fakes`) |
|---|---|---|---|
| `ConfigRepository` | `SharedPrefsConfigRepository` | — | `InMemoryConfigRepository` |
| `NewsRepository` | `HttpNewsRepository` | (web: mesmo, com proxy) | `ControlledNewsRepository` |
| `WindowService` | `DesktopWindowService` | `NoopWindowService` | `RecordingWindowService` |
| `OverlayService` | `AndroidOverlayService` | `NoopOverlayService` | `FakeOverlayService` |
| `LinkLauncher` | `UrlLauncherLinkLauncher` | — | `RecordingLinkLauncher` |
| `ClipboardService` | `SystemClipboardService` | — | `RecordingClipboard` |

### 5.3 Serviços de domínio (puros)

| Serviço | O que decide |
|---|---|
| `TipSelector` | Pool de dicas (categorias desligadas, dicas próprias, fallback), sorteio ponderado pelo perfil, "dica do dia" determinística pelo **dia local**, sem repetir a anterior. |
| `InterestProfile` | Deltas de 👍/👎/notícia/onboarding, faixa de score, peso mínimo, mapa tema→categorias, ranking. |
| `DayLog` | Formato de data/hora, filtro do dia, retenção de 30 dias, relatório Markdown. |
| `RelativeTime` | "agora" / "há N min" / "há N h" / "dd/mm". |

---

## 6. Fluxos principais

### 6.1 Inicialização

```mermaid
sequenceDiagram
    participant M as main()
    participant W as DesktopWindowService
    participant D as AppDependencies
    participant B as BuddyApp
    participant C as ConfigController
    participant A as AssistantController
    participant S as SettingsController

    M->>W: initialize(transparent) [só desktop]
    M->>D: production(platform)
    M->>B: runApp(BuddyApp)
    B->>C: load()
    C-->>B: BuddyConfig
    B->>A: start()
    A->>A: agenda dicas automáticas (intervalo da config)
    alt primeira execução
        A->>A: após 900ms abre painel de onboarding
    else
        A->>A: 500ms aceno · 1s saudação no balão
    end
    B->>S: init() (lê estado real da bolha Android)
```

### 6.2 Mostrar e avaliar uma dica

```mermaid
sequenceDiagram
    actor U as Usuário
    participant A as AssistantController
    participant T as TipSelector
    participant C as ConfigController
    participant R as ConfigRepository
    participant Win as WindowService

    U->>A: toque no mascote → showTip()
    A->>T: next(config, previous)
    T-->>A: Tip
    A->>A: balão visível, "falando", timers de fala (≤4,5s) e de fechar (9s)
    A->>Win: resizeAnchored(expandedSize)
    U->>A: 👍 rateCurrentTip(liked: true)
    A->>C: update(interest + 2 na categoria)
    C->>R: save(config) [fila serializada]
```

### 6.3 Carregar notícias (sem condição de corrida)

```mermaid
sequenceDiagram
    actor U as Usuário
    participant N as NewsController
    participant R as HttpNewsRepository
    participant P as FeedParser

    U->>N: select(aba A) — geração 1
    U->>N: select(aba B) — geração 2
    N->>R: fetch(url A)
    N->>R: fetch(url B)
    R->>R: UrlPolicy · timeout 12s · limite 5 MB · charset/UTF-8
    R->>P: parse(xml B)
    P-->>N: itens B (geração 2 = atual) → publica
    R-->>N: itens A (geração 1 ≠ atual) → descarta
```

### 6.4 Alterar uma configuração

```mermaid
flowchart LR
    ui[Switch/Chip na tela] --> sc[SettingsController.setX]
    sc --> cc[ConfigController.update<br/>novo BuddyConfig imutável]
    cc --> notify[notifyListeners]
    cc --> save[ConfigRepository.save<br/>fila serializada]
    notify --> ac[AssistantController<br/>reagenda dicas / fecha diário]
    notify --> nc[NewsController<br/>corrige aba ativa]
    notify --> view[AssistantSurface reconstrói]
```

### 6.5 Bolha flutuante (Android)

`SettingsController.setOverlay(true)` → `AndroidOverlayService.show()` pede a
permissão "sobrepor outros apps" e inicia o serviço em primeiro plano do
plugin. O plugin sobe um **segundo engine Flutter** que executa
`overlayMain()` → `OverlayApp`. Esse engine **não compartilha memória** com o
app: ele lê a mesma configuração via `SharedPrefsConfigRepository` e usa seu
próprio `TipSelector`.

---

## 7. Estado e persistência

`BuddyConfig` (imutável; coleções não modificáveis) é a única fonte de verdade
das preferências. Ele é salvo inteiro a cada `update`.

**Contrato de armazenamento** — estas chaves do `shared_preferences` são um
contrato com quem já usa o app. **Não renomeie** sem uma migração:

| Chave | Tipo | Conteúdo |
|---|---|---|
| `tipsEnabled` | bool | Dicas automáticas ligadas |
| `muted` | bool | Modo silencioso |
| `tipIntervalHours` | int | Intervalo das dicas (1…576; teto abaixo do limite dos timers da web) |
| `dailyTip` | bool | Dica do dia |
| `onboarded` | bool | Onboarding concluído |
| `dayLogEnabled` | bool | Diário habilitado |
| `dayLog` | JSON `[{d,t,x}]` | Anotações (data, hora, texto) |
| `customFeeds` | JSON `[{label,url}]` | Feeds do usuário |
| `disabledTabs` | string list | Temas desligados |
| `disabledTipCats` | string list | Categorias de dica desligadas |
| `enabledProviders` | string list | Veículos ligados |
| `customTips` | string list | Dicas do usuário |
| `interest` | JSON `{categoria: score}` | Perfil de interesse |

A leitura é **tolerante**: JSON corrompido ou itens com tipo errado são
ignorados (nunca derrubam o app). As gravações passam por uma **fila** para que
saves rápidos não se intercalem.

---

## 8. Segurança

| Ameaça | Mitigação | Onde |
|---|---|---|
| Link malicioso num feed (`file:`, `javascript:`, `ms-msdt:`…) | Só `http`/`https` com host são abertos | `UrlPolicy`, `UrlLauncherLinkLauncher` |
| Feed/OPML com URL perigosa | Mesma política ao buscar, adicionar e importar | `HttpNewsRepository`, `SettingsController.addFeed`, `OpmlCodec.decode` |
| Feed gigante / lento (DoS) | Limite de 5 MB (header e streaming) e timeout de 12s | `HttpNewsRepository` |
| XML malicioso | `package:xml` não resolve entidades externas (sem XXE); erros viram `NewsFetchException` | `FeedParser` |
| Texto com acentos quebrado (latin1) | UTF-8 por padrão quando não há charset | `HttpNewsRepository.decodeBody` |
| Privacidade na web (proxy de terceiros) | Proxy configurável via `--dart-define=RSS_PROXY` | `AppDependencies` |
| Fontes baixadas de terceiros em runtime | Fontes embutidas | `assets/fonts`, `AppText` |
| Backup do diário para a nuvem (Android) | `allowBackup="false"`, `usesCleartextTraffic="false"` | `AndroidManifest.xml` |
| Release Android assinado com chave de debug | Assinatura só via `key.properties` (fora do git) | `android/app/build.gradle.kts` |
| VNC exposto sem senha (Docker) | Senha obrigatória/gerada, VNC só local, portas em `127.0.0.1`, usuário sem root | `Dockerfile`, `docker-compose.yml` |
| Supply chain no CI | Actions fixadas por SHA, `permissions: contents: read`, `--enforce-lockfile`, Dependabot | `.github/` |

Como reportar vulnerabilidades: [SECURITY.md](SECURITY.md).

---

## 9. Regras invariantes

Toda mudança deve manter **todas** estas regras. O CI cobre parte delas; o
resto é verificado na revisão.

1. **Regra de dependência** da seção 3. `domain/` não importa Flutter widgets
   nem pacotes de I/O; só `app/` (e `main.dart`) conhece classes concretas.
   Garantida por `test/architecture_test.dart`.
2. **Toda URL externa passa pela `UrlPolicy`** antes de ser buscada, salva ou aberta.
3. **`BuddyConfig` é imutável** e só muda via `ConfigController.update`.
   Nunca guarde uma cópia mutável da config em outro lugar.
4. **Chaves do `shared_preferences` são contrato** (seção 7). Mudou? Escreva
   migração e teste de compatibilidade.
5. **Tempo e aleatoriedade são injetados** (`Clock`, `math.Random`) em toda regra
   que dependa deles.
6. **Controllers cancelam seus timers e removem listeners** no `dispose`.
   Callbacks assíncronos checam `mounted`/`isDisposed` antes de mexer em estado;
   os controllers usam o mixin `DisposeSafeNotifier`, que ignora avisos pós-dispose.
7. **Nenhum `catch` vazio**: trate o erro, converta para um erro de domínio
   (`NewsFetchException`) ou documente por que é seguro ignorar.
8. **`overlayMain` não pode ser renomeado** nem perder `@pragma('vm:entry-point')`.
9. **Sem dependências novas sem necessidade**; se precisar, registre um ADR.
10. **`flutter analyze --fatal-infos`, `dart format` e `flutter test` passando**
    em todo PR.

---

## 10. Como estender

**Nova fonte de notícia fixa** — adicione um `NewsSource(id, rótulo, url)` em
`NewsCatalog.topics` (ligado por padrão) ou `NewsCatalog.providers` (desligado
por padrão). Ids são permanentes (ficam salvos na config). O teste de
catálogo valida unicidade e URL segura.

**Nova dica embutida** — acrescente `Tip(categoria, texto)` em `kTipCatalog`.
Se criar categoria nova e ela tiver relação com um tema de notícia, mapeie em
`InterestProfile.newsTopicToCategories`.

**Nova preferência** — 1) campo + `copyWith` em `BuddyConfig`; 2) chave nova
em `SharedPrefsConfigRepository` (load + `_write`) com valor padrão; 3) setter
no `SettingsController`; 4) controle no `SettingsPanel`; 5) testes de
round-trip e de default.

**Novo painel** — valor em `AssistantPanel`, widget em `presentation/panels/`
(estado de UI local, ex. `TextEditingController`, fica no `State` do painel),
`PanelCard` no `AssistantSurface` e botão em `_actions`.

**Nova capacidade de plataforma** (ex.: ícone de bandeja) — defina um port em
`domain/ports/`, implemente em `infrastructure/` (+ versão no-op), injete via
`AppDependencies` e crie o dublê em `test/fakes/fakes.dart`.

**Novo formato de feed** — estenda `FeedParser` (puro, testado com strings XML);
não misture com o transporte HTTP.

---

## 11. Estratégia de testes

```
            ┌──────────────┐
            │  widget_test │  app inteiro com dublês (poucos, fluxos principais)
          ┌─┴──────────────┴─┐
          │   controllers    │  comportamento + timers (fake_async) + corrida
        ┌─┴──────────────────┴─┐
        │ data · infrastructure│  parsers, HTTP com MockClient, prefs mockadas, geometria
      ┌─┴──────────────────────┴─┐
      │     domain · core        │  regras puras, rápidas e determinísticas
      └──────────────────────────┘
```

- `test/` espelha `lib/`. Dublês dos ports ficam em `test/fakes/fakes.dart`.
- Tempo: `FixedClock`; timers: `fake_async`; HTTP: `MockClient` do pacote `http`.
- Todo bug corrigido ganha um teste que falharia antes da correção.
- **Teste de arquitetura** (`test/architecture_test.dart`): lê os imports de
  `lib/` e falha se alguma camada depender de outra fora da tabela da seção 3.
  Ao criar uma camada ou exceção nova, atualize a tabela **e** esse teste.

---

## 12. Build, CI e entrega

| Tarefa | Comando |
|---|---|
| Dependências (exatas do lockfile) | `flutter pub get --enforce-lockfile` |
| Formatação | `dart format lib test` (largura 120, em `analysis_options.yaml`) |
| Análise estática | `flutter analyze --fatal-infos` |
| Testes + cobertura | `flutter test --coverage` |
| Ícones | `dart run flutter_launcher_icons` |
| Web com proxy próprio | `flutter build web --dart-define=RSS_PROXY=https://meu-proxy/?url=` |
| Docker (web) | `docker compose up --build web` → http://localhost:8080 |
| Docker (Linux via noVNC) | `VNC_PASSWORD=... docker compose up --build ai-buddy` → http://localhost:6080/vnc.html |

O CI (`.github/workflows/ci.yml`) roda formatação, análise, testes e o
relatório de dependências desatualizadas em todo push para `main` e em PRs. O
Dependabot abre PRs semanais para pub e GitHub Actions.

---

## 13. Limitações conhecidas

- **Android Gradle Plugin, Gradle e Kotlin** seguem as versões do template do
  Flutter em uso (hoje AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20). O
  `.github/dependabot.yml` ignora minor/major deles: suba-os junto com o
  Flutter, conferindo os máximos suportados em
  `flutter_tools/lib/src/android/gradle_utils.dart`, e valide com `flutter build apk`.
- **Docker**: ainda não há imagem publicada com o Flutter 3.50; os Dockerfiles
  usam a imagem 3.44 só pelas toolchains e instalam o pacote oficial do Flutter
  conferido por SHA-256. Ao trocar a versão, atualize a URL e o hash nos dois
  Dockerfiles e o `flutter-version` do CI.
- **Web** depende de um proxy CORS; o padrão é público (`allorigins.win`).
  Para uso sério, hospede o seu.
- **iOS** não tem overlay (limite da plataforma).
- **Feeds `http://` no Android** não carregam: o app bloqueia tráfego sem TLS
  (ADR 0004). Use a versão `https://` do feed.
- **Na web** o navegador baixa o corpo inteiro antes de o limite de tamanho ser
  conferido; o limite protege a memória do parser, não a banda.
- A bolha do Android roda em outro engine: mudanças de config feitas no app só
  chegam à bolha quando ela é reaberta.
- Builds nativos de Android/iOS/macOS/Windows não rodam no CI (só análise e
  testes); valide localmente antes de publicar binários.

---

## 14. Glossário

| Termo | Significado |
|---|---|
| **Port** | Interface em `domain/ports` que o domínio/apresentação usa sem saber quem implementa. |
| **Adapter** | Implementação concreta de um port (`data/` ou `infrastructure/`). |
| **Raiz de composição** | `main.dart` + `AppDependencies`: único lugar que monta o grafo de objetos. |
| **Fonte / aba** | `NewsSource`: tema do Google Notícias, veículo ou feed do usuário. |
| **Perfil de interesse** | Mapa categoria→score que pondera o sorteio de dicas. |
| **Dica do dia** | Modo em que a dica é a mesma durante o dia local. |
| **Bolha** | Janela flutuante do Android sobre outros apps. |
| **Geração** | Contador do `NewsController` que descarta respostas de requisições antigas. |
