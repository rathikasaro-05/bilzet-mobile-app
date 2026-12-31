/// Reusable validation rules for Products & Inventory forms.
///
/// Keeping them in one file means Add, Edit, Stock In and Stock Out all show
/// the same clear error messages.
abstract final class ProductValidators {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Product name is required';
    if (text.length < 2) return 'Product name must be at least 2 characters';
    return null;
  }

  /// Prices must be valid numbers strictly greater than zero.
  static String? price(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required';
    final amount = double.tryParse(text);
    if (amount == null || amount.isNaN || amount.isInfinite) {
      return 'Enter a valid number for $label';
    }
    if (amount <= 0) return '$label must be greater than 0';
    return null;
  }

  /// Stock quantities may be zero, but never negative or fractional.
  static String? nonNegativeQuantity(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required';
    final quantity = int.tryParse(text);
    if (quantity == null) return 'Enter a whole number for $label';
    if (quantity < 0) return '$label cannot be negative';
    return null;
  }

  /// Quantity to add or remove must be a positive whole number.
  static String? positiveQuantity(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required';
    final quantity = int.tryParse(text);
    if (quantity == null) return 'Enter a whole number for $label';
    if (quantity <= 0) return '$label must be greater than 0';
    return null;
  }

  /// Optional price field used by Stock In (purchase price per unit).
  static String? optionalNonNegativePrice(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final amount = double.tryParse(text);
    if (amount == null || amount.isNaN || amount.isInfinite) {
      return 'Enter a valid number for $label';
    }
    if (amount < 0) return '$label cannot be negative';
    return null;
  }

  /// HSN code is optional; when entered it should be 4 to 8 digits.
  static String? hsnCode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{4,8}$').hasMatch(text)) {
      return 'HSN code must be 4 to 8 digits';
    }
    return null;
  }
}
