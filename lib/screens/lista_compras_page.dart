import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lista_compras_repository.dart';
import '../models/item_compra.dart';
import '../utils/formatacao.dart';

/// Tela Minha lista: itens gravados no SQLite (funciona sem internet).
class ListaComprasPage extends StatefulWidget {
  final ListaComprasRepository repositorio;
  final bool somentePendentes;

  const ListaComprasPage({
    super.key,
    required this.repositorio,
    required this.somentePendentes,
  });

  @override
  State<ListaComprasPage> createState() => _ListaComprasPageState();
}

class _ListaComprasPageState extends State<ListaComprasPage> {
  List<ItemCompra> _itens = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Lê novamente todos os registros do banco.
  Future<void> _carregar() async {
    try {
      final itens = await widget.repositorio.listar();
      if (!mounted) return;
      setState(() {
        _itens = itens;
        _carregando = false;
        _erro = null;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível ler a lista: $erro';
      });
    }
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Executa uma gravação, espera terminar e só então recarrega a tela.
  Future<void> _gravarERecarregar(Future<void> Function() gravacao) async {
    try {
      await gravacao();
    } catch (erro) {
      if (mounted) _mostrarMensagem('Não foi possível salvar: $erro');
    }
    await _carregar();
  }

  Future<void> _alterarQuantidade(ItemCompra item, int novaQuantidade) async {
    if (!ItemCompra.quantidadeValida(novaQuantidade)) {
      _mostrarMensagem('Quantidade inválida. Use um número inteiro de 1 a 99.');
      return;
    }
    await _gravarERecarregar(
      () => widget.repositorio.atualizarQuantidade(
        item.produtoId,
        novaQuantidade,
      ),
    );
  }

  Future<void> _editarQuantidade(ItemCompra item) async {
    final novaQuantidade = await showDialog<int>(
      context: context,
      builder: (context) => _DialogoQuantidade(
        nomeItem: item.nome,
        quantidadeAtual: item.quantidade,
      ),
    );
    // null = usuário cancelou; a quantidade atual é mantida.
    if (!mounted || novaQuantidade == null || novaQuantidade == item.quantidade) return;
    await _alterarQuantidade(item, novaQuantidade);
  }

  Future<void> _alternarComprado(ItemCompra item, bool comprado) async {
    await _gravarERecarregar(
      () => widget.repositorio.definirComprado(item.produtoId, comprado),
    );
  }

  Future<void> _confirmarExclusao(ItemCompra item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir item'),
        content: Text('Deseja remover "${item.nome}" da lista de compras?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return; // Cancelar mantém o item.
    await _gravarERecarregar(() => widget.repositorio.excluir(item.produtoId));
    if (mounted) _mostrarMensagem('"${item.nome}" foi removido da lista.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha lista'),
        actions: [
          IconButton(
            tooltip: 'Recarregar',
            onPressed: _carregar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _construirCorpo(context),
    );
  }

  Widget _construirCorpo(BuildContext context) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_erro!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_itens.isEmpty) {
      return const _Aviso(
        icone: Icons.shopping_cart_outlined,
        texto: 'Sua lista ainda não tem itens.\n'
            'Adicione produtos pelo Catálogo.',
      );
    }

    // O total usa TODOS os registros, inclusive os ocultos pelo filtro.
    final totalCentavos = ItemCompra.calcularTotalCentavos(_itens);

    // Os itens visíveis são derivados dos registros lidos do banco.
    final visiveis = widget.somentePendentes
        ? _itens.where((item) => !item.comprado).toList()
        : _itens;

    return Column(
      children: [
        _CartaoTotal(
          totalCentavos: totalCentavos,
          quantidadeItens: _itens.length,
          filtroAtivo: widget.somentePendentes,
          ocultos: _itens.length - visiveis.length,
        ),
        Expanded(
          child: visiveis.isEmpty
              ? const _Aviso(
                  icone: Icons.task_alt,
                  texto: 'Não há itens pendentes.\n'
                      'Desligue o filtro em Configurações para ver os comprados.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: visiveis.length,
                  itemBuilder: (context, indice) {
                    final item = visiveis[indice];
                    return _CartaoItem(
                      item: item,
                      onAlternarComprado: (valor) =>
                          _alternarComprado(item, valor),
                      onDiminuir: () =>
                          _alterarQuantidade(item, item.quantidade - 1),
                      onAumentar: () =>
                          _alterarQuantidade(item, item.quantidade + 1),
                      onEditarQuantidade: () => _editarQuantidade(item),
                      onExcluir: () => _confirmarExclusao(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CartaoTotal extends StatelessWidget {
  final int totalCentavos;
  final int quantidadeItens;
  final bool filtroAtivo;
  final int ocultos;

  const _CartaoTotal({
    required this.totalCentavos,
    required this.quantidadeItens,
    required this.filtroAtivo,
    required this.ocultos,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final descricao = StringBuffer(
      '$quantidadeItens ${quantidadeItens == 1 ? 'item' : 'itens'} na lista',
    );
    if (filtroAtivo) {
      descricao.write(' · filtro de pendentes ativo');
      if (ocultos > 0) {
        descricao.write(' ($ocultos ${ocultos == 1 ? 'oculto' : 'ocultos'})');
      }
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      color: cores.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.receipt_long, color: cores.onPrimaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total estimado',
                    style: textos.labelLarge
                        ?.copyWith(color: cores.onPrimaryContainer),
                  ),
                  Text(
                    formatarCentavos(totalCentavos),
                    style: textos.headlineSmall?.copyWith(
                      color: cores.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    descricao.toString(),
                    style: textos.bodySmall
                        ?.copyWith(color: cores.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoItem extends StatelessWidget {
  final ItemCompra item;
  final ValueChanged<bool> onAlternarComprado;
  final VoidCallback onDiminuir;
  final VoidCallback onAumentar;
  final VoidCallback onEditarQuantidade;
  final VoidCallback onExcluir;

  const _CartaoItem({
    required this.item,
    required this.onAlternarComprado,
    required this.onDiminuir,
    required this.onAumentar,
    required this.onEditarQuantidade,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cores = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
        child: Column(
          children: [
            Row(
              children: [
                Checkbox(
                  value: item.comprado,
                  onChanged: (valor) => onAlternarComprado(valor ?? false),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nome,
                        style: textos.titleMedium?.copyWith(
                          decoration: item.comprado
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        item.comprado ? 'Comprado' : 'Pendente',
                        style: textos.bodySmall?.copyWith(
                          color: item.comprado ? cores.primary : cores.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Excluir',
                  onPressed: onExcluir,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unitário: ${formatarCentavos(item.precoCentavos)}',
                          style: textos.bodyMedium,
                        ),
                        Text(
                          'Subtotal: ${formatarCentavos(item.subtotalCentavos)}',
                          style: textos.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Diminuir',
                    onPressed: item.quantidade > ItemCompra.quantidadeMinima
                        ? onDiminuir
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  InkWell(
                    onTap: onEditarQuantidade,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        '${item.quantidade}',
                        style: textos.titleMedium,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Aumentar',
                    onPressed: item.quantidade < ItemCompra.quantidadeMaxima
                        ? onAumentar
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo para digitar a quantidade. Só fecha com valores de 1 a 99.
class _DialogoQuantidade extends StatefulWidget {
  final String nomeItem;
  final int quantidadeAtual;

  const _DialogoQuantidade({
    required this.nomeItem,
    required this.quantidadeAtual,
  });

  @override
  State<_DialogoQuantidade> createState() => _DialogoQuantidadeState();
}

class _DialogoQuantidadeState extends State<_DialogoQuantidade> {
  late final TextEditingController _controlador;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _controlador = TextEditingController(text: '${widget.quantidadeAtual}');
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _salvar() {
    final valor = int.tryParse(_controlador.text.trim());
    if (valor == null || !ItemCompra.quantidadeValida(valor)) {
      setState(() {
        _mensagemErro = 'Informe um número inteiro de 1 a 99.';
      });
      return;
    }
    Navigator.of(context).pop(valor);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Alterar quantidade'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.nomeItem),
          const SizedBox(height: 12),
          TextField(
            controller: _controlador,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Quantidade (1 a 99)',
              errorText: _mensagemErro,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _salvar(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
