import 'package:flutter/material.dart';

import '../data/lista_compras_repository.dart';
import '../models/produto_remoto.dart';
import '../utils/formatacao.dart';

/// Tela Detalhes: mostra o produto escolhido e permite adicioná-lo à lista.
class DetalhesPage extends StatefulWidget {
  final ProdutoRemoto produto;
  final ListaComprasRepository repositorio;

  const DetalhesPage({
    super.key,
    required this.produto,
    required this.repositorio,
  });

  @override
  State<DetalhesPage> createState() => _DetalhesPageState();
}

class _DetalhesPageState extends State<DetalhesPage> {
  bool _salvando = false;

  Future<void> _adicionarALista() async {
    if (_salvando) return;
    setState(() => _salvando = true);

    String mensagem;
    try {
      // Aguarda a gravação terminar antes de avisar o usuário.
      final incluido = await widget.repositorio.adicionar(widget.produto);
      mensagem = incluido
          ? 'Produto adicionado à lista de compras.'
          : 'Este produto já está na lista.';
    } catch (erro) {
      mensagem = 'Não foi possível adicionar: $erro';
    }

    if (!mounted) return;
    setState(() => _salvando = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    final produto = widget.produto;
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: 200,
            child: Image.network(
              produto.imagem,
              fit: BoxFit.contain,
              errorBuilder: (context, erro, pilha) =>
                  const Icon(Icons.image_not_supported_outlined, size: 72),
            ),
          ),
          const SizedBox(height: 16),
          Text(produto.titulo, style: textos.headlineSmall),
          const SizedBox(height: 8),
          Text(
            formatarCentavos(produto.precoCentavos),
            style: textos.titleLarge,
          ),
          const SizedBox(height: 4),
          Text('Código do produto: ${produto.id}', style: textos.bodySmall),
          const SizedBox(height: 16),
          Text(produto.descricao, style: textos.bodyLarge),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _salvando ? null : _adicionarALista,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(_salvando ? 'Adicionando...' : 'Adicionar à lista'),
          ),
        ],
      ),
    );
  }
}
