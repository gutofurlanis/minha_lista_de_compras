/// Representa um registro da tabela itens_compra do SQLite.
class ItemCompra {
  final int produtoId;
  final String nome;
  final int precoCentavos;
  final int quantidade;
  final bool comprado;

  const ItemCompra({
    required this.produtoId,
    required this.nome,
    required this.precoCentavos,
    required this.quantidade,
    required this.comprado,
  });

  /// Quantidade mínima e máxima aceitas pela tabela e pela interface.
  static const int quantidadeMinima = 1;
  static const int quantidadeMaxima = 99;

  /// Subtotal = preço em centavos × quantidade (somente inteiros).
  int get subtotalCentavos => precoCentavos * quantidade;

  /// Lê um registro do banco. No SQLite, comprado é 0 (pendente) ou 1 (comprado).
  factory ItemCompra.fromMap(Map<String, Object?> mapa) {
    return ItemCompra(
      produtoId: mapa['produto_id'] as int,
      nome: mapa['nome'] as String,
      precoCentavos: mapa['preco_centavos'] as int,
      quantidade: mapa['quantidade'] as int,
      comprado: (mapa['comprado'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'produto_id': produtoId,
      'nome': nome,
      'preco_centavos': precoCentavos,
      'quantidade': quantidade,
      'comprado': comprado ? 1 : 0,
    };
  }

  /// Verifica se uma quantidade está dentro da faixa permitida (1 a 99).
  static bool quantidadeValida(int quantidade) {
    return quantidade >= quantidadeMinima && quantidade <= quantidadeMaxima;
  }

  /// Total estimado = soma dos subtotais de TODOS os itens recebidos.
  static int calcularTotalCentavos(List<ItemCompra> itens) {
    return itens.fold<int>(0, (soma, item) => soma + item.subtotalCentavos);
  }
}
