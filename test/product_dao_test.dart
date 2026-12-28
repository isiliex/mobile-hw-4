import 'dart:io';

import 'package:barcode_store/data/app_database.dart';
import 'package:barcode_store/data/product_dao.dart';
import 'package:barcode_store/models/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Product buildProduct({
  String barcodeNo = '0123456789',
  String name = 'Milk',
  int? stock = 5,
}) {
  return Product.withTax(
    barcodeNo: barcodeNo,
    productName: name,
    category: 'Food',
    unitPrice: 40,
    taxRate: 1,
    stockInfo: stock,
  );
}

/// These tests use a real SQLite file in a temporary folder.
void main() {
  late Directory folder;
  late AppDatabase database;
  late ProductDao dao;

  AppDatabase openDatabaseFile() => AppDatabase(
        factory: databaseFactoryFfi,
        path: p.join(folder.path, 'test.db'),
      );

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('barcode_store_test');
    database = openDatabaseFile();
    dao = ProductDao(database);
  });

  tearDown(() async {
    await database.close();
    await folder.delete(recursive: true);
  });

  test('inserts and finds a product, keeping the leading zero', () async {
    await dao.insert(buildProduct());

    final found = await dao.findByBarcode('0123456789');

    expect(found, isNotNull);
    expect(found!.productName, 'Milk');
    expect(found.price, 40.4);
    expect(await dao.findByBarcode('999'), isNull);
  });

  test('stock can be null', () async {
    await dao.insert(buildProduct(stock: null));
    expect((await dao.findByBarcode('0123456789'))!.stockInfo, isNull);
  });

  test('rejects a duplicate barcode and keeps the first product', () async {
    await dao.insert(buildProduct());

    await expectLater(
      dao.insert(buildProduct(name: 'Another product')),
      throwsA(isA<DuplicateBarcodeException>()),
    );

    final products = await dao.getAll();
    expect(products.single.productName, 'Milk');
  });

  test('the database itself rejects negative stock', () async {
    await expectLater(
      dao.insert(buildProduct(stock: -1)),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('updates and deletes only the given product', () async {
    await dao.insert(buildProduct(barcodeNo: '1', name: 'A'));
    await dao.insert(buildProduct(barcodeNo: '2', name: 'B'));

    await dao.update(buildProduct(barcodeNo: '1', name: 'A2', stock: null));
    expect((await dao.findByBarcode('1'))!.productName, 'A2');
    expect((await dao.findByBarcode('1'))!.stockInfo, isNull);
    expect((await dao.findByBarcode('2'))!.productName, 'B');

    await dao.delete('1');
    final products = await dao.getAll();
    expect(products.single.barcodeNo, '2');
  });

  test('data is still there after closing and reopening', () async {
    await dao.insert(buildProduct());
    await database.close();

    database = openDatabaseFile();
    final products = await ProductDao(database).getAll();

    expect(products.single.productName, 'Milk');
  });
}
