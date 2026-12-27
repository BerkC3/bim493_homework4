import '../models/product.dart';

class DuplicateBarcodeException implements Exception {
  const DuplicateBarcodeException(this.barcodeNo);

  final String barcodeNo;
}

/// The UI only knows this interface, so tests can run without a real database.
abstract class ProductRepository {
  Future<List<Product>> getAll();

  Future<Product?> findByBarcode(String barcodeNo);

  /// Throws [DuplicateBarcodeException] if the barcode is already stored.
  Future<void> insert(Product product);

  Future<void> update(Product product);

  Future<void> delete(String barcodeNo);
}
