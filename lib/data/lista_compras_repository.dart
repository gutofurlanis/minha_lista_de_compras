import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/item_compra.dart';
import '../models/produto_remoto.dart';

/// Abre o banco compras.db e executa as operações sobre os itens da lista.
class ListaComprasRepository {
  static const String _tabela = 'itens_compra';
  Database? _banco;

  Future<Database> get _database async {
    if (_banco != null) return _banco!;

    final pasta = await getDatabasesPath();
    final caminho = join(pasta, 'compras.db');

    _banco = await openDatabase(
      caminho,
      version: 1,
      onCreate: (db, versao) async {
        await db.execute('''
          CREATE TABLE itens_compra (
            produto_id INTEGER PRIMARY KEY,
            nome TEXT NOT NULL,
            preco_centavos INTEGER NOT NULL CHECK (preco_centavos >= 0),
            quantidade INTEGER NOT NULL CHECK (quantidade BETWEEN 1 AND 99),
            comprado INTEGER NOT NULL CHECK (comprado IN (0, 1))
          )
        ''');
      },
    );
    return _banco!;
  }

  /// Adiciona um produto à lista.
  ///
  /// Retorna true se o item foi incluído e false se ele já estava na lista
  /// (nesse caso o registro atual é mantido sem alteração).
  /// A consulta e a inclusão usam o mesmo objeto da transação.
  Future<bool> adicionar(ProdutoRemoto produto) async {
    final db = await _database;
    return db.transaction<bool>((txn) async {
      final existentes = await txn.query(
        _tabela,
        columns: ['produto_id'],
        where: 'produto_id = ?',
        whereArgs: [produto.id],
      );
      if (existentes.isNotEmpty) return false;

      final item = ItemCompra(
        produtoId: produto.id,
        nome: produto.titulo,
        precoCentavos: produto.precoCentavos,
        quantidade: 1,
        comprado: false,
      );
      await txn.insert(
        _tabela,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      return true;
    });
  }

  /// Lê todos os itens gravados (funciona sem internet).
  Future<List<ItemCompra>> listar() async {
    final db = await _database;
    final linhas = await db.query(_tabela, orderBy: 'nome COLLATE NOCASE');
    return linhas.map(ItemCompra.fromMap).toList();
  }

  /// Altera a quantidade. Só aceita valores inteiros de 1 a 99.
  Future<void> atualizarQuantidade(int produtoId, int quantidade) async {
    if (!ItemCompra.quantidadeValida(quantidade)) {
      throw ArgumentError('A quantidade deve estar entre 1 e 99.');
    }
    final db = await _database;
    await db.update(
      _tabela,
      {'quantidade': quantidade},
      where: 'produto_id = ?',
      whereArgs: [produtoId],
    );
  }

  /// Marca o item como comprado (1) ou pendente (0).
  Future<void> definirComprado(int produtoId, bool comprado) async {
    final db = await _database;
    await db.update(
      _tabela,
      {'comprado': comprado ? 1 : 0},
      where: 'produto_id = ?',
      whereArgs: [produtoId],
    );
  }

  /// Apaga o registro pelo ID.
  Future<void> excluir(int produtoId) async {
    final db = await _database;
    await db.delete(
      _tabela,
      where: 'produto_id = ?',
      whereArgs: [produtoId],
    );
  }
}
