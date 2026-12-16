# 0003 — Configuração imutável com um único dono

- **Status:** Aceito
- **Data:** 2026-12-15

## Contexto
A configuração era um objeto mutável alterado por vários pontos da UI, com
persistência disparada sem ordem garantida — saves podiam se intercalar e
mudanças "por baixo" não notificavam ninguém.

## Decisão
`BuddyConfig` é imutável (coleções não modificáveis, `copyWith`). Só o
`ConfigController.update(fn)` troca o estado: notifica ouvintes e salva. O
repositório serializa as gravações numa fila. Outros controllers reagem
observando o `ConfigController` (ex.: reagendar dicas quando o intervalo muda).

## Alternativas consideradas
- **Objeto mutável + `setState` em cada tela** — o estado anterior; frágil.
- **Persistir chave a chave** — mais eficiente, mas abre espaço para estados
  parcialmente gravados; a config é pequena.

## Consequências
- Mudanças são previsíveis, testáveis e sempre persistidas na ordem certa.
- Cada alteração grava a config inteira (aceitável pelo tamanho).
- As chaves de armazenamento viram contrato (ARCHITECTURE.md §7).
