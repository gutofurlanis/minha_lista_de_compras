import 'package:flutter/material.dart';

import 'data/lista_compras_repository.dart';
import 'screens/catalogo_page.dart';
import 'screens/configuracoes_page.dart';
import 'screens/lista_compras_page.dart';
import 'services/preferencias_service.dart';
import 'services/produtos_api_service.dart';

Future<void> main() async {
  // Necessário para usar plugins (SharedPreferences) antes do runApp.
  WidgetsFlutterBinding.ensureInitialized();

  final servicoPreferencias = PreferenciasService();
  final preferencias = await servicoPreferencias.carregar();

  runApp(
    MinhaListaApp(
      servicoPreferencias: servicoPreferencias,
      preferenciasIniciais: preferencias,
    ),
  );
}

/// Raiz do app. Guarda o tema e o filtro perto do MaterialApp.
class MinhaListaApp extends StatefulWidget {
  final PreferenciasService servicoPreferencias;
  final Preferencias preferenciasIniciais;

  const MinhaListaApp({
    super.key,
    required this.servicoPreferencias,
    required this.preferenciasIniciais,
  });

  @override
  State<MinhaListaApp> createState() => _MinhaListaAppState();
}

class _MinhaListaAppState extends State<MinhaListaApp> {
  late bool _temaEscuro;
  late bool _somentePendentes;

  @override
  void initState() {
    super.initState();
    _temaEscuro = widget.preferenciasIniciais.temaEscuro;
    _somentePendentes = widget.preferenciasIniciais.somentePendentes;
  }

  /// Grava primeiro; só depois da gravação o app muda de tema.
  Future<void> _alterarTemaEscuro(bool valor) async {
    await widget.servicoPreferencias.salvarTemaEscuro(valor);
    if (!mounted) return;
    setState(() => _temaEscuro = valor);
  }

  /// Grava primeiro; só depois da gravação o filtro é aplicado.
  Future<void> _alterarSomentePendentes(bool valor) async {
    await widget.servicoPreferencias.salvarSomentePendentes(valor);
    if (!mounted) return;
    setState(() => _somentePendentes = valor);
  }

  @override
  Widget build(BuildContext context) {
    const corBase = Colors.green;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Minha Lista de Compras',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: corBase),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: corBase,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _temaEscuro ? ThemeMode.dark : ThemeMode.light,
      home: HomePage(
        temaEscuro: _temaEscuro,
        somentePendentes: _somentePendentes,
        onTemaEscuroAlterado: _alterarTemaEscuro,
        onSomentePendentesAlterado: _alterarSomentePendentes,
      ),
    );
  }
}

/// Organiza a navegação entre Catálogo, Minha lista e Configurações.
class HomePage extends StatefulWidget {
  final bool temaEscuro;
  final bool somentePendentes;
  final Future<void> Function(bool) onTemaEscuroAlterado;
  final Future<void> Function(bool) onSomentePendentesAlterado;

  const HomePage({
    super.key,
    required this.temaEscuro,
    required this.somentePendentes,
    required this.onTemaEscuroAlterado,
    required this.onSomentePendentesAlterado,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProdutosApiService _servicoApi = ProdutosApiService();
  final ListaComprasRepository _repositorio = ListaComprasRepository();

  int _indice = 0;

  // Muda sempre que a aba Minha lista é aberta, para recarregar o banco.
  int _versaoLista = 0;

  void _selecionarAba(int indice) {
    setState(() {
      if (indice == 1) _versaoLista++;
      _indice = indice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack mantém o catálogo carregado ao trocar de aba.
      body: IndexedStack(
        index: _indice,
        children: [
          CatalogoPage(
            servicoApi: _servicoApi,
            repositorio: _repositorio,
          ),
          ListaComprasPage(
            key: ValueKey<int>(_versaoLista),
            repositorio: _repositorio,
            somentePendentes: widget.somentePendentes,
          ),
          ConfiguracoesPage(
            temaEscuro: widget.temaEscuro,
            somentePendentes: widget.somentePendentes,
            onTemaEscuroAlterado: widget.onTemaEscuroAlterado,
            onSomentePendentesAlterado: widget.onSomentePendentesAlterado,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: _selecionarAba,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Minha lista',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Configurações',
          ),
        ],
      ),
    );
  }
}
