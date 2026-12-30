/// Form validation helpers shared by authentication and onboarding screens.
///
/// Each validator returns `null` when the value is valid, or an error message
/// string when it is not. That is the contract `TextFormField.validator` expects.
abstract final class InputValidators {
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value, {bool optional = false}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return optional ? null : 'Email address is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Accepts a 10-digit Indian mobile number, with or without a +91 prefix.
  static String? mobile(String? value, {bool optional = false}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return optional ? null : 'Mobile number is required';
    }
    final normalized = text
        .replaceAll(RegExp(r'[\s\-()]'), '')
        .replaceFirst(RegExp(r'^\+?91'), '');
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(normalized)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  /// GSTIN is optional. When entered, it must be exactly 15 characters
  /// (uppercase letters and digits). A stricter official GSTIN format/checksum
  /// can be added once the company confirms its requirements.
  static String? gstin(String? value, {bool optional = true}) {
    final text = value?.trim().toUpperCase() ?? '';
    if (text.isEmpty) {
      return optional ? null : 'GSTIN is required';
    }
    if (text.length != 15 || !RegExp(r'^[A-Z0-9]{15}$').hasMatch(text)) {
      return 'GSTIN must be 15 alphanumeric characters';
    }
    return null;
  }

  static String? pincode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Pincode is required';
    if (!RegExp(r'^\d{6}$').hasMatch(text)) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }
}
