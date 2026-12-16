/// Uma dica exibida pelo mascote: categoria (rótulo do balão) + texto.
class Tip {
  const Tip(this.category, this.text);

  final String category;
  final String text;

  /// Categoria atribuída às dicas escritas pelo próprio usuário.
  static const customCategory = 'Sua dica';

  @override
  bool operator ==(Object other) => other is Tip && other.category == category && other.text == text;

  @override
  int get hashCode => Object.hash(category, text);

  @override
  String toString() => 'Tip($category: $text)';
}
