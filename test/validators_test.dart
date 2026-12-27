import 'package:bim493_homework4/models/product.dart';
import 'package:bim493_homework4/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('required fields reject empty values', () {
    expect(Validators.barcode('  '), isNotNull);
    expect(Validators.requiredText('', 'Category'), 'Category is required');
    expect(Validators.unitPrice(''), isNotNull);
    expect(Validators.taxRate(''), isNotNull);
  });

  test('stock is optional but cannot be negative', () {
    expect(Validators.stock(''), isNull);
    expect(Validators.stock('0'), isNull);
    expect(Validators.stock('-1'), 'Stock cannot be negative');
    expect(Validators.stock('1.5'), isNotNull);
  });

  test('price accepts dot and comma', () {
    expect(Validators.parsePrice('24.90'), 24.9);
    expect(Validators.parsePrice('24,90'), 24.9);
    expect(Validators.unitPrice('-5'), 'Unit price cannot be negative');
    expect(Validators.unitPrice('abc'), isNotNull);
  });

  test('tax rate must be between 0 and 100', () {
    expect(Validators.taxRate('0'), isNull);
    expect(Validators.taxRate('100'), isNull);
    expect(Validators.taxRate('101'), isNotNull);
  });

  test('price includes tax', () {
    expect(Product.calculatePrice(100, 20), 120);
    expect(Product.calculatePrice(24.9, 10), 27.39);
    expect(Product.calculatePrice(30.5, 1), 30.81);
  });

  test('a product without stock survives the map conversion', () {
    const product = Product(
      barcodeNo: '1',
      productName: 'Water',
      category: 'Drinks',
      unitPrice: 10,
      taxRate: 1,
      price: 10.1,
    );
    final copy = Product.fromMap(product.toMap());
    expect(copy.stockInfo, isNull);
    expect(copy.price, 10.1);
  });
}
