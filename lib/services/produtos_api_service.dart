import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/produto_remoto.dart';

/// Responsável apenas pela comunicação HTTP com a API de produtos.
class ProdutosApiService {
  static const String _endereco = 'https://dummyjson.com/products?limit=20';
  static const Duration _tempoLimite = Duration(seconds: 15);

  Future<List<ProdutoRemoto>> buscarProdutos() async {
    final url = Uri.parse(_endereco);

    // O timeout evita que o app fique esperando para sempre sem rede.
    final resposta = await http.get(url).timeout(_tempoLimite);

    if (resposta.statusCode != 200) {
      throw Exception('Erro HTTP ${resposta.statusCode}');
    }

    // bodyBytes + utf8.decode evita problemas com acentos.
    final dynamic dados = jsonDecode(utf8.decode(resposta.bodyBytes));

    if (dados is! Map<String, dynamic>) {
      throw const FormatException('Resposta JSON inesperada.');
    }

    final dynamic itens = dados['products'];
    if (itens is! List) {
      throw const FormatException('A chave "products" não é uma lista.');
    }

    return itens
        .map((item) => ProdutoRemoto.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
