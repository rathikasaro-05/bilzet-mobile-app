/// Small formatting helpers shared across BILZET screens.
abstract final class AppFormat {
  /// Formats a number as Indian rupees, e.g. 245 -> "₹245.00".
  static String rupees(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  /// Short date + time used for Stock History rows.
  static String dateTime(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day/$month/${value.year}, $hour:$minute';
  }
}
