import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import 'app_database.dart';

/// Thrown when a product with the same barcode is already in the database.
class DuplicateBarcodeException implements Exception {
  const DuplicateBarcodeException(this.barcodeNo);

  final String barcodeNo;

  @override
  String toString() => 'A product with barcode $barcodeNo already exists.';
}

/// Data access layer: every SQL operation of the app is in this class.
class ProductDao {
  ProductDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Product>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.tableName,
      orderBy: 'ProductName COLLATE NOCASE, BarcodeNo',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> findByBarcode(String barcodeNo) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.tableName,
      where: 'BarcodeNo = ?',
      whereArgs: [barcodeNo],
      limit: 1,
    );
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  Future<void> insert(Product product) async {
    final db = await _appDatabase.database;
    try {
      await db.insert(AppDatabase.tableName, product.toMap());
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw DuplicateBarcodeException(product.barcodeNo);
      }
      rethrow;
    }
  }

  Future<void> update(Product product) async {
    final db = await _appDatabase.database;
    await db.update(
      AppDatabase.tableName,
      product.toMap(),
      where: 'BarcodeNo = ?',
      whereArgs: [product.barcodeNo],
    );
  }

  Future<void> delete(String barcodeNo) async {
    final db = await _appDatabase.database;
    await db.delete(
      AppDatabase.tableName,
      where: 'BarcodeNo = ?',
      whereArgs: [barcodeNo],
    );
  }
}
