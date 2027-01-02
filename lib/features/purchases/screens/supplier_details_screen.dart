import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/purchases_provider.dart';
import '../providers/suppliers_provider.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/purchase_card.dart';

/// Task 3: Supplier contact details and that supplier's purchase history.
class SupplierDetailsScreen extends ConsumerWidget {
  const SupplierDetailsScreen({super.key, required this.id});

  final String id;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref,
      String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Delete supplier?',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Are you sure you want to delete $name? Past purchase bills '
          'will still be visible in Purchase History.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.white,
              minimumSize: const Size(0, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    ref.read(suppliersProvider.notifier).deleteSupplier(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Supplier deleted successfully')),
    );
    context.go(AppRoutes.suppliers);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supplier = ref.watch(supplierByIdProvider(id));
    final purchases = ref.watch(purchasesBySupplierProvider(id));

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.suppliers),
        ),
        title: const Text('Supplier Details'),
        centerTitle: true,
        actions: [
          if (supplier != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              tooltip: 'Edit Supplier',
              onPressed: () =>
                  context.push(AppRoutes.supplierPath(id, '/edit')),
            ),
        ],
      ),
      child: supplier == null
          ? EmptyStateCard(
              icon: Icons.person_off_outlined,
              title: 'Supplier Not Found',
              message: 'This supplier may have been deleted.',
              secondaryLabel: 'Back to Suppliers',
              onSecondary: () => context.go(AppRoutes.suppliers),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                        supplier.name,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supplier.addressLine,
                        style: const TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ContactRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone Number',
                        value: supplier.phone,
                      ),
                      if (supplier.email != null) ...[
                        const SizedBox(height: 10),
                        _ContactRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: supplier.email!,
                        ),
                      ],
                      if (supplier.gstin != null) ...[
                        const SizedBox(height: 10),
                        _ContactRow(
                          icon: Icons.numbers,
                          label: 'GSTIN',
                          value: supplier.gstin!,
                        ),
                      ],
                      const SizedBox(height: 10),
                      _ContactRow(
                        icon: Icons.location_on_outlined,
                        label: 'Address',
                        value: supplier.address,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'New Purchase',
                        icon: Icons.add_shopping_cart,
                        height: 46,
                        onPressed: () =>
                            context.push(AppRoutes.newPurchase, extra: id),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Purchase History (${purchases.length})',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (purchases.isEmpty)
                  EmptyStateCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'No Purchases Yet',
                    message: 'Record a purchase from this supplier to see it here.',
                  )
                else
                  Column(
                    children: [
                      for (final purchase in purchases) ...[
                        PurchaseCard(
                          purchase: purchase,
                          onTap: () => context.push(
                            AppRoutes.purchasePath(purchase.id),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Delete Supplier',
                  icon: Icons.delete_outline,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => _confirmDelete(context, ref, supplier.name),
                ),
              ],
            ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.lightBackground, size: 17),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.lightBackground,
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
