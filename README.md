# AI Buddy

[![CI](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)
[![Licença: MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-D97757.svg)](LICENSE)

Assistente flutuante animado que fica sempre no topo da tela e mostra **dicas**
e **notícias** (RSS, com busca por tema e feeds próprios). Aprende o que você
curte com 👍/👎 e tem um **diário do dia** opcional que gera um relatório em
Markdown. Tudo fica no seu aparelho — sem contas e sem servidor.

Um único código Dart/Flutter roda em **Windows, macOS, Linux, Android, iOS e web**.

| Plataforma | Flutua sobre outros apps? | Como |
|---|---|---|
| Windows / macOS / Linux | ✅ | Janela transparente, sem moldura, sempre no topo |
| Android | ✅ | Bolha flutuante (pede permissão de sobreposição) |
| iOS | ❌ (limite da Apple) | App normal com o mascote |
| Web | — | App no navegador (precisa de um proxy CORS para as notícias) |

## Começando

Pré-requisitos: **Flutter 3.50+** (Dart 3.14+) e as toolchains de cada
plataforma (Visual Studio C++ no Windows, Xcode no macOS/iOS,
`clang`/`gtk`/`ninja`/`libx11-dev`/`libxi-dev` no Linux, Android Studio para Android).

```bash
git clone <url-deste-repositório>
cd ai_buddy
flutter pub get --enforce-lockfile

flutter run -d windows      # ou macos / linux / chrome
flutter run -d <android>    # device ou emulador
```

No desktop, o Buddy abre no canto inferior direito. **Toque** no mascote para
uma dica, **toque duas vezes** para abrir o menu (notícias, configurações,
diário, minimizar) e **arraste** para mover. "Sair" fica em Configurações.

No Android, ative **Bolha flutuante** em Configurações.

### Com Docker (sem instalar o Flutter)

```bash
# Versão web: http://localhost:8080
docker compose up --build web

# App Linux num desktop virtual: http://localhost:6080/vnc.html
VNC_PASSWORD=escolha-uma-senha docker compose up --build ai-buddy
```

As portas só ficam acessíveis no próprio computador (`127.0.0.1`). Sem
`VNC_PASSWORD`, uma senha aleatória é gerada e mostrada no log.

### Notícias na versão web

O navegador bloqueia RSS de outros domínios (CORS), então a versão web busca
os feeds por um proxy. O padrão é um proxy público (`allorigins.win`), que
nem sempre está no ar. Para uso real, hospede um proxy seu e compile com:

```bash
flutter build web --dart-define=RSS_PROXY=https://seu-proxy.exemplo/?url=
# ou: docker compose build --build-arg RSS_PROXY=https://seu-proxy.exemplo/?url= web
```

Os apps nativos não usam proxy.

## Desenvolvimento

```bash
dart format lib test              # formatação (largura 120)
flutter analyze --fatal-infos     # análise estática (regras estritas)
flutter test --coverage           # testes
dart run flutter_launcher_icons   # regenera os ícones a partir de assets/icon.png
```

O CI roda os três primeiros em todo PR.

- **Arquitetura:** [ARCHITECTURE.md](ARCHITECTURE.md) traz o mapa completo:
  camadas, componentes, fluxos, regras invariantes e como estender.
- **Decisões:** [docs/adr/](docs/adr/README.md).
- **Como contribuir:** [CONTRIBUTING.md](CONTRIBUTING.md).

### Personalizar rapidamente

| O quê | Onde |
|---|---|
| Dicas embutidas | `lib/data/catalogs/tips_catalog.dart` |
| Temas e veículos de notícia | `lib/data/catalogs/news_catalog.dart` |
| Cores e tipografia | `lib/presentation/theme/app_theme.dart` |
| Desenho do mascote | `lib/presentation/mascot/mascot_painter.dart` |

### Publicar

```bash
flutter build windows | macos | linux | web
flutter build appbundle     # Android: exige android/key.properties (ver android/key.properties.example)
flutter build ipa           # iOS: exige conta Apple Developer
```

Sem `android/key.properties`, o release do Android sai **sem assinatura**: ele
nunca é assinado com a chave de debug.

## Privacidade

- Preferências, perfil de interesse e diário ficam **só no aparelho**
  (`shared_preferences`). No Android o backup automático está desligado.
- O único tráfego de rede é o download dos feeds que você escolheu (e, na web,
  pelo proxy configurado). As fontes vão embutidas no app.

## Segurança

Encontrou uma vulnerabilidade? Siga o [SECURITY.md](SECURITY.md). Não abra
issue pública.

## Licença

[MIT](LICENSE). As fontes Nunito e Inter seguem a
[SIL Open Font License](assets/fonts/OFL-Inter.txt).
