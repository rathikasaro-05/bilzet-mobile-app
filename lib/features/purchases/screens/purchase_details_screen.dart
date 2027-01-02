import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../inventory/providers/products_provider.dart';
import '../models/purchase.dart';
import '../providers/purchases_provider.dart';
import '../widgets/empty_state_card.dart';

/// Tasks 10, 12, 13: full purchase bill, GST/total breakdown and confirmation
/// that the purchased quantities were added to inventory.
class PurchaseDetailsScreen extends ConsumerWidget {
  const PurchaseDetailsScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchase = ref.watch(purchaseByIdProvider(id));
    final justSaved = GoRouterState.of(context).extra == true;

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.go(AppRoutes.purchases),
        ),
        title: const Text('Purchase Details'),
        centerTitle: true,
        actions: [
          if (purchase != null)
            IconButton(
              icon: const Icon(Icons.print_outlined,
                  color: AppColors.primary),
              tooltip: 'Print',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Printing will be available once the backend is connected.',
                  ),
                ),
              ),
            ),
        ],
      ),
      child: purchase == null
          ? EmptyStateCard(
              icon: Icons.receipt_long_outlined,
              title: 'Purchase Not Found',
              message: 'This purchase bill may have been removed.',
              secondaryLabel: 'Back to Purchases',
              onSecondary: () => context.go(AppRoutes.purchases),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (justSaved) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.successBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.success),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle,
                            color: AppColors.success, size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Purchase Completed! Stock has been updated '
                            'successfully in your inventory',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        purchase.billNo,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppFormat.dateTime(purchase.date),
                        style: const TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        purchase.supplierName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        purchase.type.label,
                        style: const TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 12,
                        ),
                      ),
                      if (purchase.notes != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Notes: ${purchase.notes}',
                          style: const TextStyle(
                            color: AppColors.lightBackground,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Items (${purchase.itemCount})',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      for (final item in purchase.items) ...[
                        _ItemRow(item: item),
                        const Divider(height: 16, color: AppColors.border),
                      ],
                      _SummaryRow(
                        label: 'Subtotal',
                        value: AppFormat.rupees(purchase.subtotal),
                      ),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'GST',
                        value: AppFormat.rupees(purchase.gstTotal),
                      ),
                      const Divider(height: 18, color: AppColors.border),
                      _SummaryRow(
                        label: 'Total Amount',
                        value: AppFormat.rupees(purchase.totalAmount),
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Updated Stock',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      for (final item in purchase.items) ...[
                        Builder(
                          builder: (context) {
                            final product =
                                ref.watch(productByIdProvider(item.productId));
                            return _StockRow(
                              name: item.productName,
                              detail: product == null
                                  ? 'Product no longer in inventory'
                                  : 'Current Stock: '
                                      '${product.currentStock} ${product.unit}',
                              added: '+${item.quantity} ${item.unit}',
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Back to Purchases',
                  icon: Icons.arrow_back,
                  onPressed: () => context.go(AppRoutes.purchases),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'View Supplier',
                  icon: Icons.storefront_outlined,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.go(
                    AppRoutes.supplierPath(purchase.supplierId),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final PurchaseItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.productName,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              AppFormat.rupees(item.amount),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${item.quantity} ${item.unit} × '
          '${AppFormat.rupees(item.unitPrice)}  •  '
          'GST ${item.gstRate.toStringAsFixed(0)}%',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.name,
    required this.detail,
    required this.added,
  });

  final String name;
  final String detail;
  final String added;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                detail,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          added,
          style: const TextStyle(
            color: AppColors.success,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: emphasize ? AppColors.primary : AppColors.textSecondary,
              fontSize: emphasize ? 15 : 13,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: emphasize ? 17 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
