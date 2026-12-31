import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../models/product.dart';

/// Reusable stock status chip: In Stock, Low Stock or Out of Stock.
///
/// Low Stock uses an amber warning icon so the user can spot products that
/// need restocking at a glance.
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final StockStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, icon, foreground, background) = switch (status) {
      StockStatus.inStock => (
          'In Stock',
          Icons.check_circle_outline,
          AppColors.success,
          AppColors.successBackground,
        ),
      StockStatus.lowStock => (
          'Low Stock',
          Icons.warning_amber_rounded,
          AppColors.warning,
          AppColors.warningBackground,
        ),
      StockStatus.outOfStock => (
          'Out of Stock',
          Icons.error_outline,
          AppColors.danger,
          AppColors.dangerBackground,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: foreground, size: compact ? 13 : 15),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
