import 'package:flutter/material.dart';

import '../data/lista_compras_repository.dart';
import '../models/produto_remoto.dart';
import '../services/produtos_api_service.dart';
import '../utils/formatacao.dart';
import 'detalhes_page.dart';

/// Tela Catálogo: consulta a API e mostra nome, preço e imagem.
class CatalogoPage extends StatefulWidget {
  final ProdutosApiService servicoApi;
  final ListaComprasRepository repositorio;

  const CatalogoPage({
    super.key,
    required this.servicoApi,
    required this.repositorio,
  });

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  late Future<List<ProdutoRemoto>> _produtosFuturos;

  @override
  void initState() {
    super.initState();
    // O Future é criado uma vez e guardado; o build apenas o observa.
    _produtosFuturos = widget.servicoApi.buscarProdutos();
  }

  /// Cria um NOVO Future, o que faz um novo GET (atualizar / tentar novamente).
  void _recarregar() {
    setState(() {
      _produtosFuturos = widget.servicoApi.buscarProdutos();
    });
  }

  void _abrirDetalhes(ProdutoRemoto produto) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => DetalhesPage(
          produto: produto,
          repositorio: widget.repositorio,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: _recarregar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<ProdutoRemoto>>(
        future: _produtosFuturos,
        builder: (context, snapshot) {
          // Carregando
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          // Erro
          if (snapshot.hasError) {
            return _MensagemErro(onTentarNovamente: _recarregar);
          }

          // Lista vazia
          final produtos = snapshot.data ?? <ProdutoRemoto>[];
          if (produtos.isEmpty) {
            return const Center(child: Text('Nenhum produto retornado.'));
          }

          // Resultados
          return ListView.separated(
            itemCount: produtos.length,
            separatorBuilder: (context, indice) => const Divider(height: 1),
            itemBuilder: (context, indice) {
              final produto = produtos[indice];
              return ListTile(
                leading: SizedBox(
                  width: 56,
                  height: 56,
                  child: Image.network(
                    produto.imagem,
                    fit: BoxFit.cover,
                    errorBuilder: (context, erro, pilha) =>
                        const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
                title: Text(produto.titulo),
                subtitle: Text(formatarCentavos(produto.precoCentavos)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _abrirDetalhes(produto),
              );
            },
          );
        },
      ),
    );
  }
}

class _MensagemErro extends StatelessWidget {
  final VoidCallback onTentarNovamente;

  const _MensagemErro({required this.onTentarNovamente});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Não foi possível carregar o catálogo.\n'
              'Verifique sua conexão com a internet.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
