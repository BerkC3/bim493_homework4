import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._repository);

  final ProductRepository _repository;

  List<Product> _products = [];
  String? _searchedBarcode;
  bool _isLoading = true;
  bool _hasError = false;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get isFiltered => _searchedBarcode != null;

  /// All products, or only the searched one after a successful search.
  List<Product> get products => isFiltered
      ? _products.where((p) => p.barcodeNo == _searchedBarcode).toList()
      : List.unmodifiable(_products);

  Future<void> load() async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();
    try {
      _products = await _repository.getAll();
    } catch (e) {
      debugPrint('Could not load products: $e');
      _hasError = true;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Returns false if there is no product with this barcode.
  Future<bool> search(String barcodeNo) async {
    final product = await _repository.findByBarcode(barcodeNo);
    _searchedBarcode = product?.barcodeNo;
    notifyListeners();
    return product != null;
  }

  void clearSearch() {
    _searchedBarcode = null;
    notifyListeners();
  }

  Future<void> add(Product product) async {
    await _repository.insert(product);
    _searchedBarcode = null;
    await load();
  }

  Future<void> update(Product product) async {
    await _repository.update(product);
    await load();
  }

  Future<void> delete(String barcodeNo) async {
    await _repository.delete(barcodeNo);
    if (_searchedBarcode == barcodeNo) _searchedBarcode = null;
    await load();
  }
}
