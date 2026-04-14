import 'package:app_loja/models/product.model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'produtos.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE produtos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            preco REAL NOT NULL,
            descricao TEXT NOT NULL,
            imagemUrl TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertProduto(Produto produto) async {
    final db = await database;
    return db.insert('produtos', produto.toMap());
  }

  Future<List<Produto>> getProdutos() async {
    final db = await database;
    final result = await db.query('produtos', orderBy: 'id DESC');
    return result.map(Produto.fromMap).toList();
  }

  Future<int> updateProduto(Produto produto) async {
    final db = await database;
    return db.update(
      'produtos',
      produto.toMap(),
      where: 'id = ?',
      whereArgs: [produto.id],
    );
  }

  Future<int> deleteProduto(int id) async {
    final db = await database;
    return db.delete('produtos', where: 'id = ?', whereArgs: [id]);
  }
}
