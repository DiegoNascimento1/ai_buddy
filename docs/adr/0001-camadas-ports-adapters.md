# 0001 — Arquitetura em camadas com ports & adapters

- **Status:** Aceito
- **Data:** 2026-12-15

## Contexto
A primeira versão concentrava UI, regras, rede, persistência e chamadas de
plataforma num único widget de ~1.400 linhas. Isso impedia testar regras sem
subir a UI, espalhava `if (plataforma)` e tornava cada mudança arriscada.

## Decisão
Separar o código em `core/`, `domain/` (entidades, serviços puros e ports),
`data/` e `infrastructure/` (adapters), `presentation/` (controllers + widgets)
e `app/` (raiz de composição). Dependências apontam para dentro: `domain/` não
conhece Flutter widgets, rede, disco nem plugins.

## Alternativas consideradas
- **Manter um widget por tela com lógica embutida** — rápido, mas não testável
  e não escala com contribuidores.
- **Clean Architecture completa com use cases por ação** — burocrática demais
  para o tamanho do app; os serviços de domínio + controllers cobrem o papel.

## Consequências
- Regras de negócio testadas com testes de unidade rápidos e determinísticos.
- Plataformas novas entram como novos adapters, sem tocar em controllers.
- Mais arquivos; a regra de dependência precisa ser vigiada na revisão
  (ver ARCHITECTURE.md §3 e §9).
