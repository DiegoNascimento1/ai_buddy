import '../../domain/entities/tip.dart';

/// Catálogo de dicas embutido no app. Edite/adicione à vontade:
/// cada item é `Tip(categoria, texto)`.
const List<Tip> kTipCatalog = [
  Tip('Atalho', 'Ctrl+Shift+T reabre a última aba fechada no navegador. Salva o dia mais do que parece.'),
  Tip('Git', 'Commitou na branch errada? git stash, troca de branch, git stash pop. Sem drama.'),
  Tip('AI Code', 'Crie um AI.md na raiz do repo com convenções e comandos. O AI passa a errar bem menos.'),
  Tip('SQL', 'Antes de criar índice único, ache as duplicatas: GROUP BY ... HAVING COUNT(*) > 1.'),
  Tip('Debug', 'Bug que some quando você observa? Provavelmente é race condition ou cache. Olhe a ordem das coisas.'),
  Tip('PIX', 'Idempotência é rei: toda callback de pagamento precisa tolerar reentrega sem duplicar efeito.'),
  Tip('Foco', 'Regra dos 2 minutos: se leva menos de 2 min, faça agora em vez de anotar pra depois.'),
  Tip('Git', 'git log --oneline --graph --all mostra o histórico de um jeito que faz sentido.'),
  Tip('Terminal', '!! repete o último comando. sudo !! repete ele com sudo. Clássico.'),
  Tip('AI Code', 'Peça os testes ANTES de refatorar. Aí você refatora com rede de segurança.'),
  Tip('SQL', 'Índice composto: a ordem das colunas importa. Coloque a mais seletiva (ou a do filtro) primeiro.'),
  Tip('Saúde', 'Regra 20-20-20: a cada 20 min, olhe 20 segundos pra algo a uns 6 metros. Seus olhos agradecem.'),
  Tip(
    'Reconciliação',
    'Divergência de saldo quase sempre é transação contada duas vezes ou status pendente. Comece por aí.',
  ),
  Tip('VS Code', 'Ctrl+P e digite : número pra pular pra uma linha. @ pula pra símbolos do arquivo.'),
  Tip('Mentalidade', 'Código chato e óbvio > código esperto e ilegível. O "você do futuro" vai preferir o chato.'),
  Tip('Git', 'Mensagem de commit no imperativo: "Adiciona X", não "Adicionado X". Combina com os gerados pelo Git.'),
  Tip('API', 'Versione a API desde o dia 1 (/v1/). Mudar contrato sem versão quebra quem confia em você.'),
  Tip('Backup', 'Backup que você nunca testou restaurar não é backup, é esperança. Teste a restauração.'),
  Tip('Pausa', 'Travou há mais de 30 min? Levante, ande, beba água. A solução costuma vir longe da tela.'),
  Tip('Markdown', 'Três crases + a linguagem (sql, dart, php) deixam o bloco de código colorido em quase todo lugar.'),
  Tip('AI Code', 'Cole o stack trace inteiro, não só a última linha. O contexto acima quase sempre tem a causa raiz.'),
  Tip('Segurança', 'Nunca logue dados sensíveis (token, CPF, chave Pix). Log é texto que vaza fácil.'),
  Tip('Produtividade', 'Feche as abas. Cada uma aberta é uma decisão pendente ocupando espaço na sua cabeça.'),
  Tip('DevOps', 'Se um deploy te dá medo, faça deploys menores e mais frequentes. Medo é sinal de lote grande demais.'),
];

/// Categorias distintas de um catálogo, em ordem alfabética.
List<String> tipCategoriesOf(List<Tip> catalog) => catalog.map((t) => t.category).toSet().toList()..sort();
