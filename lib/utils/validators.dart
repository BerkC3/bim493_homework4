/// Form rules. Each function returns an error message, or null if valid.
class Validators {
  const Validators._();

  static String? requiredText(String? value, String fieldName) =>
      _clean(value).isEmpty ? '$fieldName is required' : null;

  static String? barcode(String? value) {
    final text = _clean(value);
    if (text.isEmpty) return 'Barcode is required';
    if (!RegExp(r'^[A-Za-z0-9-]+$').hasMatch(text)) {
      return 'Use only letters, digits and "-"';
    }
    return null;
  }

  static String? unitPrice(String? value) {
    if (_clean(value).isEmpty) return 'Unit price is required';
    final price = parsePrice(value);
    if (price == null) return 'Enter a valid price, e.g. 24.90';
    if (price < 0) return 'Unit price cannot be negative';
    return null;
  }

  static String? taxRate(String? value) {
    if (_clean(value).isEmpty) return 'Tax rate is required';
    final rate = parseInteger(value);
    if (rate == null) return 'Enter a whole number';
    if (rate < 0 || rate > 100) return 'Must be between 0 and 100';
    return null;
  }

  /// Stock is optional, so an empty field is fine.
  static String? stock(String? value) {
    if (_clean(value).isEmpty) return null;
    final stock = parseInteger(value);
    if (stock == null) return 'Enter a whole number';
    if (stock < 0) return 'Stock cannot be negative';
    return null;
  }

  /// Accepts both "24.90" and "24,90".
  static double? parsePrice(String? value) {
    final text = _clean(value).replaceAll(',', '.');
    if (!RegExp(r'^-?\d{1,9}(\.\d{1,2})?$').hasMatch(text)) return null;
    return double.parse(text);
  }

  static int? parseInteger(String? value) {
    final text = _clean(value);
    if (!RegExp(r'^-?\d{1,9}$').hasMatch(text)) return null;
    return int.parse(text);
  }

  static String _clean(String? value) => (value ?? '').trim();
}
