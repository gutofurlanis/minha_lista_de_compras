/// Representa um produto recebido da API REST (DummyJSON).
///
/// Cada produto da chave "products" do JSON vira um objeto desta classe.
class ProdutoRemoto {
  final int id;
  final String titulo;
  final double preco;
  final String descricao;
  final String imagem;

  const ProdutoRemoto({
    required this.id,
    required this.titulo,
    required this.preco,
    required this.descricao,
    required this.imagem,
  });

  /// Converte UM produto do JSON (um Map) em um objeto Dart.
  ///
  /// id e price chegam como num; por isso usamos toInt() e toDouble().
  factory ProdutoRemoto.fromJson(Map<String, dynamic> json) {
    return ProdutoRemoto(
      id: (json['id'] as num).toInt(),
      titulo: json['title'] as String? ?? 'Produto sem nome',
      preco: (json['price'] as num).toDouble(),
      descricao: json['description'] as String? ?? '',
      imagem: json['thumbnail'] as String? ?? '',
    );
  }

  /// Preço convertido para centavos, como é gravado no SQLite.
  int get precoCentavos => (preco * 100).round();
}
