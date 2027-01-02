import '../../../core/validators/input_validators.dart';
import '../../inventory/validators/product_validators.dart';

/// Validation rules shared by Supplier and Purchase forms.
///
/// Reuses the app-wide validators for name, mobile, email and GSTIN so error
/// messages stay consistent with Auth and Business Onboarding.
abstract final class PurchaseValidators {
  static String? supplierName(String? value) {
    final error = InputValidators.required(value, fieldName: 'Supplier Name');
    if (error != null) return error;
    if (value!.trim().length < 2) {
      return 'Supplier Name must be at least 2 characters';
    }
    return null;
  }

  static String? phone(String? value) => InputValidators.mobile(value);

  static String? email(String? value) =>
      InputValidators.email(value, optional: true);

  static String? gstin(String? value) =>
      InputValidators.gstin(value, optional: true);

  static String? address(String? value) {
    final error = InputValidators.required(value, fieldName: 'Address');
    if (error != null) return error;
    if (value!.trim().length < 5) {
      return 'Address must be at least 5 characters';
    }
    return null;
  }

  /// Quantity on a purchase line must be a positive whole number.
  static String? quantity(String? value) =>
      ProductValidators.positiveQuantity(value, 'Quantity');

  /// Purchase price must be a positive number.
  static String? unitPrice(String? value) =>
      ProductValidators.price(value, 'Purchase Price');
}
