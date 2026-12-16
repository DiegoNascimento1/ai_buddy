# 0005 — Mascote vetorial próprio e fontes embutidas

- **Status:** Aceito
- **Data:** 2026-12-15

## Contexto
O app usava um sprite de mascote de terceiros e baixava as fontes do Google em
tempo de execução (`google_fonts`). Para um projeto público isso traz risco de
direitos de imagem, dependência de rede e exposição do IP do usuário a terceiros.

## Decisão
- O mascote é desenhado em código (`MascotPainter`): o mesmo personagem do
  ícone do app (`assets/icon.png`), com olhos que piscam e boca que fala.
- Nunito e Inter (licença OFL) vão em `assets/fonts/` como fontes variáveis; o
  peso é aplicado também pelo eixo `wght`. O pacote `google_fonts` foi removido.

## Alternativas consideradas
- **Manter o sprite** — risco de direitos autorais/marca em repositório público.
- **Animação Rive/Lottie** — mais rica, porém nova dependência e asset binário;
  pode vir depois num ADR próprio.

## Consequências
- Sem tráfego de rede para fontes; app funciona offline (exceto notícias).
- O APK/bundle cresce ~1,1 MB pelas fontes.
- Licenças das fontes acompanham o projeto (`assets/fonts/OFL-*.txt`).
