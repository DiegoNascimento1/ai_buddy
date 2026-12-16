# 0006 — Proxy CORS configurável na web

- **Status:** Aceito
- **Data:** 2026-12-15

## Contexto
No navegador, buscar RSS de outra origem é bloqueado por CORS. A versão
anterior usava um proxy público fixo no código, que vê todas as buscas do
usuário e poderia alterar o conteúdo.

## Decisão
O prefixo do proxy vem de `--dart-define=RSS_PROXY=...` (padrão: proxy público
`allorigins.win`, para a versão web funcionar sem configuração). Vazio desliga
o proxy. O proxy só é usado na web; nativo busca direto.

## Alternativas consideradas
- **Backend próprio** — resolve de vez, mas cria infraestrutura para manter.
- **Remover a versão web** — perderia a forma mais fácil de experimentar o app.

## Consequências
- Quem publicar a versão web deve apontar para um proxy próprio.
- Os links ainda passam pela `UrlPolicy`; o proxy não amplia o que é aberto.
