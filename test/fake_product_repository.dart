import 'package:bim493_homework4/data/product_repository.dart';
import 'package:bim493_homework4/models/product.dart';

/// Keeps products in memory so the tests need no device or database.
class FakeProductRepository implements ProductRepository {
  final Map<String, Product> _items = {};

  @override
  Future<List<Product>> getAll() async => _items.values.toList();

  @override
  Future<Product?> findByBarcode(String barcodeNo) async => _items[barcodeNo];

  @override
  Future<void> insert(Product product) async {
    if (_items.containsKey(product.barcodeNo)) {
      throw DuplicateBarcodeException(product.barcodeNo);
    }
    _items[product.barcodeNo] = product;
  }

  @override
  Future<void> update(Product product) async =>
      _items[product.barcodeNo] = product;

  @override
  Future<void> delete(String barcodeNo) async => _items.remove(barcodeNo);
}
