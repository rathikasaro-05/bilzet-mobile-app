import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/purchases_provider.dart';
import '../providers/suppliers_provider.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/supplier_card.dart';

/// Task 1: Supplier list with search by name or mobile number.
class SupplierListScreen extends ConsumerWidget {
  const SupplierListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(filteredSuppliersProvider);
    final allSuppliers = ref.watch(suppliersProvider);
    final purchases = ref.watch(purchasesProvider);
    final search = ref.watch(supplierSearchProvider);

    final purchaseCounts = <String, int>{};
    for (final purchase in purchases) {
      purchaseCounts[purchase.supplierId] =
          (purchaseCounts[purchase.supplierId] ?? 0) + 1;
    }

    void goToAddSupplier() => context.push(AppRoutes.addSupplier);

    return AppScreen(
      appBar: AppBar(
        title: const Text('Suppliers'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.primary),
            tooltip: 'Add Supplier',
            onPressed: goToAddSupplier,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onChanged: (value) =>
                ref.read(supplierSearchProvider.notifier).set(value),
            decoration: InputDecoration(
              hintText: 'Search by name or mobile',
              prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
              suffixIcon: search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () =>
                          ref.read(supplierSearchProvider.notifier).clear(),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${suppliers.length} supplier'
                  '${suppliers.length == 1 ? '' : 's'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: goToAddSupplier,
                  icon: const Icon(Icons.add, size: 18),
                  label: const FittedBox(
                    child: Text('Add Supplier'),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (allSuppliers.isEmpty)
            EmptyStateCard(
              icon: Icons.storefront_outlined,
              title: 'No Suppliers Yet',
              message: 'Add your first supplier to start purchasing products.',
              actionLabel: 'Add Supplier',
              onAction: goToAddSupplier,
            )
          else if (suppliers.isEmpty)
            EmptyStateCard(
              icon: Icons.search_off,
              title: 'No Matching Suppliers',
              message: 'Try another supplier name or mobile number.',
              secondaryLabel: 'Clear Search',
              onSecondary: () =>
                  ref.read(supplierSearchProvider.notifier).clear(),
            )
          else
            Column(
              children: [
                for (final supplier in suppliers) ...[
                  SupplierCard(
                    supplier: supplier,
                    purchaseCount: purchaseCounts[supplier.id] ?? 0,
                    onTap: () =>
                        context.push(AppRoutes.supplierPath(supplier.id)),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.newPurchase),
            icon: const Icon(Icons.shopping_cart_outlined, size: 18),
            label: const Text('New Purchase'),
          ),
        ],
      ),
    );
  }
}
