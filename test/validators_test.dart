import 'package:barcode_store/models/product.dart';
import 'package:barcode_store/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('barcode must be 1-14 digits', () {
    expect(Validators.barcode(''), isNotNull);
    expect(Validators.barcode('12a'), isNotNull);
    expect(Validators.barcode('123456789012345'), isNotNull);
    expect(Validators.barcode('0869012345678'), isNull);
  });

  test('required text cannot be empty or only spaces', () {
    expect(Validators.requiredText('', 'Category'), 'Category is required');
    expect(Validators.requiredText('   ', 'Category'), isNotNull);
    expect(Validators.requiredText('Drinks', 'Category'), isNull);
  });

  test('unit price must be a positive number with at most two decimals', () {
    for (final invalid in ['', '-5', '0', 'abc', '1.234', '1.2.3']) {
      expect(Validators.unitPrice(invalid), isNotNull, reason: invalid);
    }
    expect(Validators.unitPrice('12.50'), isNull);
    expect(Validators.unitPrice('12,50'), isNull);
  });

  test('tax rate must be between 0 and 100', () {
    for (final invalid in ['', '-1', '101', '1.5']) {
      expect(Validators.taxRate(invalid), isNotNull, reason: invalid);
    }
    expect(Validators.taxRate('0'), isNull);
    expect(Validators.taxRate('20'), isNull);
  });

  test('stock is optional but cannot be negative', () {
    expect(Validators.stock(''), isNull);
    expect(Validators.stock('0'), isNull);
    expect(Validators.stock('-1'), 'Stock cannot be negative');
    expect(Validators.stock('2-3'), isNotNull);
  });

  test('price is unit price plus tax, rounded to two decimals', () {
    expect(Product.calculatePrice(100, 20), 120);
    expect(Product.calculatePrice(12.5, 10), 13.75);
    expect(Product.calculatePrice(19.99, 0), 19.99);
    expect(Product.calculatePrice(0.99, 1), 1);
  });
}
