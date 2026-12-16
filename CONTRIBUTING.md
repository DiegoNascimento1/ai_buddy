# Como contribuir

Obrigado pelo interesse! Este guia explica como propor mudanças de um jeito
que facilite a revisão.

## Antes de começar

1. Leia o [ARCHITECTURE.md](ARCHITECTURE.md), principalmente as seções
   **Regras invariantes** e **Como estender**.
2. Para mudanças grandes (novo recurso, nova dependência, mudança de
   arquitetura), abra primeiro uma **issue** para alinhar a ideia.
3. Procure issues marcadas com `good first issue` se for sua primeira contribuição.
4. Use o **Flutter 3.50.3** (Dart 3.14), a mesma versão do CI. Versões
   diferentes podem trazer lints novos e reprovar o PR.
5. No Linux, até o `flutter test` compila código nativo: instale antes
   `libgtk-3-dev libx11-dev libxi-dev` (e `clang`). No Windows é preciso o
   Visual Studio com C++; no macOS, o Xcode.

## Fluxo de trabalho

1. Faça um fork e crie uma branch a partir de `main`:
   `git checkout -b feat/nome-curto` (ou `fix/...`, `docs/...`, `refactor/...`).
2. Faça a mudança **com testes**. Todo bug corrigido ganha um teste que falharia
   antes da correção.
3. Rode localmente:
   ```bash
   flutter pub get --enforce-lockfile
   dart format lib test
   flutter analyze --fatal-infos
   flutter test
   ```
4. Abra o Pull Request preenchendo o template. Um PR = um assunto.

`main` é protegida: só recebe mudanças por PR revisado e com CI verde.

## Padrões de código

- **Camadas e dependências** conforme o ARCHITECTURE.md §3: `domain/` não
  importa Flutter widgets nem I/O, e só `app/` conhece classes concretas.
  O `test/architecture_test.dart` quebra se um import violar essa regra.
- **Estado imutável:** a configuração muda apenas via `ConfigController.update`.
- **Injete** tempo (`Clock`), aleatoriedade (`Random`) e plataforma (ports).
- **Sem `catch` vazio.** Converta o erro para um erro de domínio ou explique
  por que é seguro ignorar.
- **URLs externas** sempre passam pela `UrlPolicy`.
- Nomes em inglês no código; textos de interface e documentação em português.
- Comentários explicam o **porquê**, não o quê.

## Mensagens de commit

Use [Conventional Commits](https://www.conventionalcommits.org/pt-br/) no imperativo:

```
feat(news): adiciona aba de feeds favoritos
fix(diary): corrige virada do dia no fuso local
docs(architecture): detalha o fluxo da bolha Android
```

Tipos comuns: `feat`, `fix`, `refactor`, `test`, `docs`, `ci`, `chore`, `build`.

## Dependências

Novas dependências precisam de justificativa no PR (e de um ADR se afetarem a
arquitetura). Prefira o SDK do Flutter/Dart. Atualizações de rotina chegam
pelo Dependabot.

## Decisões de arquitetura

Mudou uma decisão estrutural? Registre em `docs/adr/` usando o
[template](docs/adr/template.md).

## Código de conduta

Ao participar, você concorda com o [Código de Conduta](CODE_OF_CONDUCT.md).
