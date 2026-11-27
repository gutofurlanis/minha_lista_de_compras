import 'package:flutter/material.dart';

/// Tela Configurações: tema escuro e filtro "Mostrar somente pendentes".
///
/// Os valores e a gravação ficam no MinhaListaApp (main.dart); esta tela só
/// mostra os controles e chama as funções recebidas.
class ConfiguracoesPage extends StatefulWidget {
  final bool temaEscuro;
  final bool somentePendentes;
  final Future<void> Function(bool) onTemaEscuroAlterado;
  final Future<void> Function(bool) onSomentePendentesAlterado;

  const ConfiguracoesPage({
    super.key,
    required this.temaEscuro,
    required this.somentePendentes,
    required this.onTemaEscuroAlterado,
    required this.onSomentePendentesAlterado,
  });

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  bool _salvando = false;

  Future<void> _alterar(
    Future<void> Function(bool) acao,
    bool valor,
  ) async {
    setState(() => _salvando = true);
    try {
      await acao(valor);
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar: $erro')),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Tema escuro'),
            subtitle: const Text('Aplica o tema escuro em todas as telas'),
            value: widget.temaEscuro,
            onChanged: _salvando
                ? null
                : (valor) => _alterar(widget.onTemaEscuroAlterado, valor),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.filter_alt_outlined),
            title: const Text('Mostrar somente pendentes'),
            subtitle: const Text(
              'Oculta da Minha lista os itens marcados como comprados',
            ),
            value: widget.somentePendentes,
            onChanged: _salvando
                ? null
                : (valor) =>
                    _alterar(widget.onSomentePendentesAlterado, valor),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'As duas escolhas ficam salvas no aparelho e são restauradas '
              'quando o aplicativo é aberto novamente.',
            ),
          ),
        ],
      ),
    );
  }
}
