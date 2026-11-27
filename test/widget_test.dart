// Testes de unidade das regras de cálculo e da conversão do JSON.
// Execute com: flutter test
import 'package:flutter_test/flutter_test.dart';

import 'package:minha_lista_de_compras/models/item_compra.dart';
import 'package:minha_lista_de_compras/models/produto_remoto.dart';
import 'package:minha_lista_de_compras/utils/formatacao.dart';

void main() {
  test('ProdutoRemoto.fromJson converte um produto da API', () {
    final produto = ProdutoRemoto.fromJson({
      'id': 1,
      'title': 'Essence Mascara Lash Princess',
      'description': 'Descrição de teste',
      'price': 9.99,
      'thumbnail': 'https://exemplo.com/imagem.png',
    });

    expect(produto.id, 1);
    expect(produto.titulo, 'Essence Mascara Lash Princess');
    expect(produto.preco, 9.99);
    expect(produto.precoCentavos, 999);
  });

  test('price inteiro no JSON também vira double', () {
    final produto = ProdutoRemoto.fromJson({'id': 2, 'title': 'X', 'price': 8});
    expect(produto.preco, 8.0);
    expect(produto.precoCentavos, 800);
  });

  test('exemplo do roteiro: total estimado de US\$ 45.50', () {
    const itens = [
      ItemCompra(
        produtoId: 1,
        nome: 'Produto A',
        precoCentavos: 1250,
        quantidade: 3,
        comprado: true, // oculto pelo filtro, mas entra no total
      ),
      ItemCompra(
        produtoId: 2,
        nome: 'Produto B',
        precoCentavos: 800,
        quantidade: 1,
        comprado: false,
      ),
    ];

    expect(itens[0].subtotalCentavos, 3750);
    expect(ItemCompra.calcularTotalCentavos(itens), 4550);
    expect(formatarCentavos(4550), 'US\$ 45.50');
  });

  test('quantidade aceita somente 1 a 99', () {
    expect(ItemCompra.quantidadeValida(0), isFalse);
    expect(ItemCompra.quantidadeValida(1), isTrue);
    expect(ItemCompra.quantidadeValida(99), isTrue);
    expect(ItemCompra.quantidadeValida(100), isFalse);
  });

  test('fromMap lê 0 como pendente e 1 como comprado', () {
    final pendente = ItemCompra.fromMap({
      'produto_id': 5,
      'nome': 'Item',
      'preco_centavos': 100,
      'quantidade': 2,
      'comprado': 0,
    });
    final comprado = ItemCompra.fromMap({
      'produto_id': 6,
      'nome': 'Item',
      'preco_centavos': 100,
      'quantidade': 2,
      'comprado': 1,
    });

    expect(pendente.comprado, isFalse);
    expect(comprado.comprado, isTrue);
  });
}
