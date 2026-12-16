# 0002 — Estado com `ChangeNotifier` e injeção de dependência manual

- **Status:** Aceito
- **Data:** 2026-12-15

## Contexto
Precisávamos separar estado/comportamento da UI e permitir trocar
implementações (plataforma real, no-op, dublês de teste).

## Decisão
- Controllers estendem `ChangeNotifier` (do próprio Flutter) e a UI escuta com
  `ListenableBuilder`.
- Dependências são passadas pelo construtor. `AppDependencies.production()` é a
  única fábrica que conhece as classes concretas; `BuddyApp` cria e descarta os
  controllers.

## Alternativas consideradas
- **provider / riverpod / bloc / get_it** — boas ferramentas, mas adicionam
  dependências e conceitos para um app com cinco controllers.

## Consequências
- Zero dependências extras de gerência de estado/DI; fácil de entender.
- Os testes montam um `AppDependencies` com dublês (ver `test/widget_test.dart`).
- Se o número de controllers crescer muito, reavaliar com um novo ADR.
