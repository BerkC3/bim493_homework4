import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import 'product_repository.dart';

class SqfliteProductRepository implements ProductRepository {
  static const _table = 'ProductTable';

  Future<Database>? _database;

  Future<Database> get _db => _database ??= _open();

  Future<Database> _open() async {
    try {
      return await openDatabase(
        p.join(await getDatabasesPath(), 'products.db'),
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $_table (
            BarcodeNo   TEXT PRIMARY KEY NOT NULL,
            ProductName TEXT NOT NULL,
            Category    TEXT NOT NULL,
            UnitPrice   REAL NOT NULL CHECK (UnitPrice >= 0),
            TaxRate     INTEGER NOT NULL CHECK (TaxRate BETWEEN 0 AND 100),
            Price       REAL NOT NULL CHECK (Price >= 0),
            StockInfo   INTEGER CHECK (StockInfo >= 0)
          )
        '''),
      );
    } catch (_) {
      // Forget the failed attempt so that "Try again" really opens it again.
      _database = null;
      rethrow;
    }
  }

  @override
  Future<List<Product>> getAll() async {
    final db = await _db;
    final rows = await db.query(_table, orderBy: 'ProductName COLLATE NOCASE');
    return rows.map(Product.fromMap).toList();
  }

  @override
  Future<Product?> findByBarcode(String barcodeNo) async {
    final db = await _db;
    final rows = await db.query(
      _table,
      where: 'BarcodeNo = ?',
      whereArgs: [barcodeNo],
      limit: 1,
    );
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  @override
  Future<void> insert(Product product) async {
    final db = await _db;
    try {
      await db.insert(_table, product.toMap());
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateBarcodeException(product.barcodeNo);
      }
      rethrow;
    }
  }

  @override
  Future<void> update(Product product) async {
    final db = await _db;
    await db.update(
      _table,
      product.toMap(),
      where: 'BarcodeNo = ?',
      whereArgs: [product.barcodeNo],
    );
  }

  @override
  Future<void> delete(String barcodeNo) async {
    final db = await _db;
    await db.delete(_table, where: 'BarcodeNo = ?', whereArgs: [barcodeNo]);
  }
}
