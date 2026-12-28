import 'package:barcode_store/data/product_dao.dart';
import 'package:barcode_store/main.dart';
import 'package:barcode_store/models/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the products in memory, so the screens can be tested on their own.
class FakeProductDao implements ProductDao {
  FakeProductDao(List<Product> products)
      : _rows = {for (final product in products) product.barcodeNo: product};

  final Map<String, Product> _rows;

  @override
  Future<List<Product>> getAll() async => _rows.values.toList();

  @override
  Future<Product?> findByBarcode(String barcodeNo) async => _rows[barcodeNo];

  @override
  Future<void> insert(Product product) async {
    if (_rows.containsKey(product.barcodeNo)) {
      throw DuplicateBarcodeException(product.barcodeNo);
    }
    _rows[product.barcodeNo] = product;
  }

  @override
  Future<void> update(Product product) async =>
      _rows[product.barcodeNo] = product;

  @override
  Future<void> delete(String barcodeNo) async => _rows.remove(barcodeNo);
}

final milk = Product.withTax(
  barcodeNo: '111',
  productName: 'Milk',
  category: 'Food',
  unitPrice: 40,
  taxRate: 1,
  stockInfo: 5,
);
final pen = Product.withTax(
  barcodeNo: '222',
  productName: 'Pen',
  category: 'Stationery',
  unitPrice: 10,
  taxRate: 20,
);

Future<void> openApp(
  WidgetTester tester, {
  Size size = const Size(400, 900),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(BarcodeStoreApp(dao: FakeProductDao([milk, pen])));
  await tester.pumpAndSettle();
}

Future<void> searchFor(WidgetTester tester, String barcode) async {
  await tester.enterText(find.byType(TextField), barcode);
  await tester.tap(find.text('Search'));
  await tester.pumpAndSettle();
}

Future<void> fillForm(WidgetTester tester, {String stock = ''}) async {
  await tester.enterText(find.byKey(const Key('nameField')), 'Tea');
  await tester.enterText(find.byKey(const Key('categoryField')), 'Drinks');
  await tester.enterText(find.byKey(const Key('unitPriceField')), '100');
  await tester.enterText(find.byKey(const Key('taxRateField')), '20');
  await tester.enterText(find.byKey(const Key('stockField')), stock);
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Save'));
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows cards on a phone and a table on a wide screen', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.byType(Card), findsNWidgets(2));
    expect(find.byType(DataTable), findsNothing);

    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('search shows only the product with that barcode', (
    tester,
  ) async {
    await openApp(tester);
    await searchFor(tester, '222');
    expect(find.byKey(const ValueKey('222')), findsOneWidget);
    expect(find.byKey(const ValueKey('111')), findsNothing);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('111')), findsOneWidget);
  });

  testWidgets('unknown barcode leads to the add form and adds the product', (
    tester,
  ) async {
    await openApp(tester);
    await searchFor(tester, '333');
    expect(
      find.text('Product not found. Would you like to add a new product?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.text('333'), findsOneWidget);

    await fillForm(tester);
    expect(find.text('₺120.00'), findsOneWidget);
    await save(tester);
    expect(find.byKey(const ValueKey('333')), findsOneWidget);
    expect(find.text('Product added.'), findsOneWidget);
  });

  testWidgets('form rejects empty fields, negative stock and duplicates', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await save(tester);
    expect(find.text('Enter a barcode number'), findsOneWidget);
    expect(find.text('Product name is required'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('barcodeField')), '111');
    await fillForm(tester, stock: '-3');
    await save(tester);
    expect(find.text('Stock cannot be negative'), findsOneWidget);

    await fillForm(tester);
    await save(tester);
    expect(
      find.text('A product with this barcode already exists'),
      findsOneWidget,
    );
  });

  testWidgets('edits a product with the same form', (tester) async {
    await openApp(tester);
    await searchFor(tester, '111');
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit product'), findsOneWidget);

    await fillForm(tester);
    await save(tester);
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
  });

  testWidgets('deletes a product only after confirmation', (tester) async {
    await openApp(tester);
    await searchFor(tester, '111');

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('111')), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('111')), findsNothing);
    expect(find.byKey(const ValueKey('222')), findsOneWidget);
  });
}
