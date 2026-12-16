# Política de segurança

## Versões suportadas

Correções de segurança são feitas na versão mais recente da branch `main`.

## Como reportar uma vulnerabilidade

**Não abra issue pública.** Use o reporte privado do GitHub:
aba **Security** → **Report a vulnerability** neste repositório.

Inclua:
- descrição do problema e do impacto;
- passos para reproduzir (feed/OPML de exemplo, plataforma, versão);
- se possível, uma sugestão de correção.

Você recebe uma confirmação de recebimento em até 7 dias. Após a correção,
damos crédito no CHANGELOG (se você quiser).

## Escopo

Interessam especialmente:
- conteúdo externo (RSS/Atom/OPML) que leve o app a abrir, buscar ou executar
  algo fora da `UrlPolicy` (ver ARCHITECTURE.md §8);
- vazamento das preferências ou do diário locais;
- problemas na configuração de Docker/CI que exponham o ambiente.

Fora do escopo: indisponibilidade de feeds ou proxies de terceiros.
