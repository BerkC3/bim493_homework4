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

  final String barcodeNo;
  final String productName;
  final String category;
  final double unitPrice;
  final int taxRate;

  /// Sale price, tax included.
  final double price;

  /// Null means the stock was never entered, which is not the same as 0.
  final int? stockInfo;

  static double calculatePrice(double unitPrice, int taxRate) {
    // Whole kurus values avoid double errors: 30.50 + 1% must give 30.81.
    final kurus = (unitPrice * 100).round() * (100 + taxRate);
    return ((kurus + 50) ~/ 100) / 100;
  }

  Map<String, Object?> toMap() => {
    'BarcodeNo': barcodeNo,
    'ProductName': productName,
    'Category': category,
    'UnitPrice': unitPrice,
    'TaxRate': taxRate,
    'Price': price,
    'StockInfo': stockInfo,
  };

  factory Product.fromMap(Map<String, Object?> map) => Product(
    barcodeNo: map['BarcodeNo'] as String,
    productName: map['ProductName'] as String,
    category: map['Category'] as String,
    unitPrice: (map['UnitPrice'] as num).toDouble(),
    taxRate: map['TaxRate'] as int,
    price: (map['Price'] as num).toDouble(),
    stockInfo: map['StockInfo'] as int?,
  );
}
