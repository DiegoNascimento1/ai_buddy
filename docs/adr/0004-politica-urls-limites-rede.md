# 0004 — Política de URLs e limites de rede

- **Status:** Aceito
- **Data:** 2026-12-15

## Contexto
Links e endereços de feed vêm de conteúdo externo (RSS, OPML colado). A versão
anterior abria qualquer link com o navegador do sistema, o que permitiria a um
feed malicioso acionar `file:` ou esquemas de protocolo do Windows
(`ms-msdt:`, `search-ms:`). Também não havia limite de tamanho de resposta e o
texto sem charset declarado era lido como latin1.

## Decisão
- Uma única regra, `UrlPolicy.isSafeWebUrl`: só `http`/`https` com host.
  Aplicada ao buscar, adicionar, importar e abrir.
- `HttpNewsRepository` limita a resposta a 5 MB (header e streaming), aplica
  timeout total de 12s e decodifica como UTF-8 quando não há charset.
- Erros de rede/formato viram `NewsFetchException` (nada de `catch` genérico na UI).

## Alternativas consideradas
- **Lista de esquemas proibidos** — sempre incompleta; lista de permitidos é mais segura.
- **Só https** — vários feeds legítimos ainda servem http; o Android já bloqueia
  cleartext por padrão (`usesCleartextTraffic="false"`).

## Consequências
- Superfície de ataque por conteúdo externo reduzida e testada.
- No Android, um feed `http://` pode ser adicionado mas não carrega (o sistema
  bloqueia cleartext) e aparece com o erro genérico de conexão. Optamos por
  manter o bloqueio em vez de liberar tráfego sem TLS no app inteiro.
- Feeds acima de 5 MB não carregam (ajustável no construtor).
