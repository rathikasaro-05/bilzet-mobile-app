import 'package:material_ui/material_ui.dart';

/// Central place for all BILZET brand colors.
///
/// Keeping colors in one file means if the design changes, you only edit here
/// instead of hunting through every screen.
abstract final class AppColors {
  // Exact colors from the BILZET design reference.
  static const Color primary = Color(0xFF0B2E6B);
  static const Color blue = Color(0xFF2563EB);
  static const Color success = Color(0xFF22C55E);
  static const Color lightBackground = Color(0xFFF5F9FF);
  static const Color white = Color(0xFFFFFFFF);

  // Exact shades taken from the official BILZET logo.
  static const Color brandNavy = Color(0xFF0E305D);
  static const Color brandBlue = Color(0xFF134E86);
  static const Color brandTeal = Color(0xFF31B5B7);

  // Supporting shades used for text, borders, and error messages.
  static const Color textSecondary = Color(0xFF5B6B84);
  static const Color border = Color(0xFFD7E3F4);
  static const Color error = Color(0xFFDC2626);
}
