/// Validation rules of the form. Each one returns an error message, or null
/// when the value is valid.
class Validators {
  const Validators._();

  static const int maxBarcodeLength = 14;
  static const double maxUnitPrice = 10000000;

  static String? barcode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a barcode number';
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) {
      return 'Barcode can only contain digits';
    }
    if (text.length > maxBarcodeLength) {
      return 'Barcode can have at most $maxBarcodeLength digits';
    }
    return null;
  }

  static String? requiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? unitPrice(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Unit price is required';
    if (text.startsWith('-')) return 'Unit price cannot be negative';
    if (!RegExp(r'^[0-9]+([.,][0-9]{1,2})?$').hasMatch(text)) {
      return 'Enter a valid price, e.g. 12.50';
    }
    final price = parsePrice(text)!;
    if (price == 0) return 'Unit price must be more than 0';
    if (price > maxUnitPrice) return 'Unit price is too high';
    return null;
  }

  static String? taxRate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Tax rate is required';
    final rate = int.tryParse(text);
    if (rate == null) return 'Enter a whole number';
    if (rate < 0 || rate > 100) return 'Must be between 0 and 100';
    return null;
  }

  /// Stock is optional, so an empty value is valid.
  static String? stock(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final stock = int.tryParse(text);
    if (stock == null) return 'Enter a whole number';
    if (stock < 0) return 'Stock cannot be negative';
    return null;
  }

  /// Accepts both "12.50" and "12,50".
  static double? parsePrice(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));
}
