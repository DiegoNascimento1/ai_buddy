/// Feed RSS adicionado pelo usuário (manualmente ou via OPML).
class CustomFeed {
  const CustomFeed(this.label, this.url);

  final String label;
  final String url;

  /// Id estável da aba deste feed. Baseado na URL (e não na posição na
  /// lista), para que remover um feed não faça a aba ativa "pular" de fonte.
  String get sourceId => 'custom:$url';

  @override
  bool operator ==(Object other) => other is CustomFeed && other.label == label && other.url == url;

  @override
  int get hashCode => Object.hash(label, url);
}
