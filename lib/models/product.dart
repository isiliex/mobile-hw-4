/// One row of the `ProductTable` table.
class Product {
  const Product({
    required this.barcodeNo,
    required this.productName,
    required this.category,
    required this.unitPrice,
    required this.taxRate,
    required this.price,
    this.stockInfo,
  });

  /// Creates a product and works out [price] from [unitPrice] and [taxRate].
  factory Product.withTax({
    required String barcodeNo,
    required String productName,
    required String category,
    required double unitPrice,
    required int taxRate,
    int? stockInfo,
  }) {
    return Product(
      barcodeNo: barcodeNo,
      productName: productName,
      category: category,
      unitPrice: unitPrice,
      taxRate: taxRate,
      price: calculatePrice(unitPrice, taxRate),
      stockInfo: stockInfo,
    );
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      barcodeNo: map['BarcodeNo'] as String,
      productName: map['ProductName'] as String,
      category: map['Category'] as String,
      // SQLite may return a whole number as int, so read it as num first.
      unitPrice: (map['UnitPrice'] as num).toDouble(),
      taxRate: map['TaxRate'] as int,
      price: (map['Price'] as num).toDouble(),
      stockInfo: map['StockInfo'] as int?,
    );
  }

  /// Text, not a number: barcodes can start with 0.
  final String barcodeNo;
  final String productName;
  final String category;

  /// Price without tax.
  final double unitPrice;

  /// Tax percentage, for example 20 for 20%.
  final int taxRate;

  /// Price including tax.
  final double price;

  /// Null means that the stock was not specified.
  final int? stockInfo;

  Map<String, Object?> toMap() {
    return {
      'BarcodeNo': barcodeNo,
      'ProductName': productName,
      'Category': category,
      'UnitPrice': unitPrice,
      'TaxRate': taxRate,
      'Price': price,
      'StockInfo': stockInfo,
    };
  }

  /// Price = UnitPrice + tax, rounded to two decimals.
  ///
  /// The unit price is converted to a whole number of cents first, so that
  /// floating point errors do not change the result.
  static double calculatePrice(double unitPrice, int taxRate) {
    final unitPriceInCents = (unitPrice * 100).round();
    final priceInCents = (unitPriceInCents * (100 + taxRate) / 100).round();
    return priceInCents / 100;
  }
}
