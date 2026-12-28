import 'package:flutter/foundation.dart';

import '../data/product_dao.dart';
import '../models/product.dart';

/// Holds the state of the product list and tells the UI when it changes.
class ProductProvider extends ChangeNotifier {
  ProductProvider(this._dao);

  final ProductDao _dao;

  List<Product> _products = [];
  String? _searchedBarcode;
  bool _isLoading = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Barcode of the last successful search, or null when all are shown.
  String? get searchedBarcode => _searchedBarcode;

  /// The products to show: only the searched one, or all of them.
  List<Product> get visibleProducts {
    if (_searchedBarcode == null) return List.unmodifiable(_products);
    return _products
        .where((product) => product.barcodeNo == _searchedBarcode)
        .toList();
  }

  Future<void> loadProducts() async {
    try {
      _products = await _dao.getAll();
      _errorMessage = null;
    } catch (error) {
      debugPrint('Products could not be loaded: $error');
      _errorMessage = 'Products could not be loaded from the database.';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Looks for the barcode in the database. Returns null if it is not there.
  Future<Product?> search(String barcodeNo) async {
    final product = await _dao.findByBarcode(barcodeNo);
    _searchedBarcode = product?.barcodeNo;
    notifyListeners();
    return product;
  }

  void clearSearch() {
    _searchedBarcode = null;
    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    await _dao.insert(product);
    _searchedBarcode = null;
    await loadProducts();
  }

  Future<void> updateProduct(Product product) async {
    await _dao.update(product);
    await loadProducts();
  }

  Future<void> deleteProduct(String barcodeNo) async {
    await _dao.delete(barcodeNo);
    if (_searchedBarcode == barcodeNo) _searchedBarcode = null;
    await loadProducts();
  }
}
