# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/);
versões seguem [SemVer](https://semver.org/lang/pt-BR/).

## [Não lançado]

### Alterado
- **Flutter 3.50.3 / Dart 3.14** (era 3.44.2 / 3.12). Agora é o mínimo exigido.
- `window_manager` 0.7 e `screen_retriever` 0.4, agora sobre `nativeapi`
  (sem código de plugin por plataforma). A janela usa a API nativa nova, sem a
  camada de compatibilidade `legacy.dart`, que está obsoleta.
- `xml` 7.2.
- Widgets Material vêm do pacote oficial `material_ui` (o
  `package:flutter/material.dart` ficou obsoleto no Flutter 3.47).
- Android: Android Gradle Plugin 9.3.1, Gradle 9.5.0 e Kotlin 2.4.20 (versões
  do template do Flutter 3.50).
- Docker e CI fixados no Flutter 3.50.3; os Dockerfiles instalam o pacote
  oficial conferido por SHA-256.
- Linux: o build passa a exigir `libx11-dev` e `libxi-dev`.

## [0.2.0] — 2026-12-15

### Segurança
- Links e feeds só aceitam `http`/`https` com host (bloqueia `file:`,
  `javascript:` e esquemas de protocolo do sistema), inclusive na importação de OPML.
- Download de feeds com limite de 5 MB e timeout total de 12s.
- Docker: VNC com senha e acessível só dentro do contêiner, portas presas ao
  `127.0.0.1`, execução sem root, imagem base fixada por digest e build pelo lockfile.
- Android: release nunca é assinado com a chave de debug; backup automático
  e tráfego sem TLS desligados.
- CI com permissões mínimas e actions fixadas por SHA; Dependabot ativo.
- Fontes embutidas (sem download do Google em tempo de execução).

### Corrigido
- Acentos quebrados em feeds UTF-8 servidos sem charset (eram lidos como latin1).
- Resposta lenta de uma aba sobrescrevia as notícias da aba escolhida depois.
- Datas RFC-822 ignoravam o fuso (`-0300`) e falhavam sem o dia da semana.
- "Dica do dia" trocava às 21h no Brasil (usava UTC), não à meia-noite local.
- Android sem permissão de internet e sem o serviço da bolha no manifesto.
- macOS sem permissão de rede no sandbox e sem a transparência da janela.
- Build web em wasm quebrava pelo import condicional `dart.library.html`.
- Switch da bolha não refletia o estado real ao reabrir o app; erros da
  plataforma não eram tratados.
- Remover um feed próprio fazia a aba ativa apontar para outro feed.
- Gravações de configuração podiam se intercalar.
- Preferência salva com tipo inesperado impedia o app de iniciar e a próxima
  gravação apagava o restante dos dados; agora a leitura é tolerante e, se
  falhar, o app segue sem sobrescrever o disco.
- Operações assíncronas terminando após fechar a tela geravam erro de
  "used after being disposed".
- "Dica do dia" mudava ao avaliar dicas ou abrir notícias no mesmo dia.
- Feeds Atom abriam o link de comentários/API em vez do artigo.
- Download de feed continuava em segundo plano depois do timeout; o buffer
  usava ~8x a memória necessária.
- Intervalo de dicas acima de ~24 dias disparava em loop na web (limite dos
  timers do navegador); teto agora é 24 dias.
- Limpeza do diário podia errar um dia na troca de horário de verão.

### Alterado
- Reestruturação em camadas (core, domain, data, infrastructure,
  presentation, app) com ports & adapters, controllers dedicados e injeção de
  dependência — ver ARCHITECTURE.md e docs/adr.
- Configuração imutável com um único dono (`ConfigController`).
- Mascote próprio desenhado em código (mesmo personagem do ícone), com piscada.
- Dependências atualizadas: `flutter_overlay_window` 1.0, `window_manager` 0.5,
  `xml` 7, `http` 1.7, `flutter_lints` 6; `google_fonts` removido.
- Análise estática estrita e formatação verificada no CI.
- Suíte de testes ampliada (22 → 103 testes), incluindo teste de widget do app
  inteiro e teste de arquitetura que impede violar a regra de dependência.
- CI fixado na mesma versão do Flutter usada no desenvolvimento (3.44.2).

### Adicionado
- Documentação de arquitetura, ADRs, guia de contribuição, política de
  segurança, código de conduta e templates de issue/PR.
- Proxy CORS da versão web configurável por `--dart-define=RSS_PROXY`.

## [0.1.0]
- Versão inicial.
