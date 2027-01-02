import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_format.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/purchases_provider.dart';
import '../providers/suppliers_provider.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/purchase_card.dart';

/// Task 6: Purchase history with search, supplier and date filters.
class PurchaseListScreen extends ConsumerWidget {
  const PurchaseListScreen({super.key});

  Future<void> _openDateFilter(BuildContext context, WidgetRef ref) async {
    final current = ref.read(purchaseFiltersProvider);
    final from = await showDatePicker(
      context: context,
      initialDate: current.dateFrom ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'From Date',
    );
    if (from == null || !context.mounted) return;
    final to = await showDatePicker(
      context: context,
      initialDate: current.dateTo ?? from,
      firstDate: from,
      lastDate: DateTime(2100),
      helpText: 'To Date',
    );
    if (to == null || !context.mounted) return;
    ref
        .read(purchaseFiltersProvider.notifier)
        .setDateRange(from: from, to: to);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(filteredPurchasesProvider);
    final allPurchases = ref.watch(purchasesProvider);
    final summary = ref.watch(purchaseSummaryProvider);
    final suppliers = ref.watch(suppliersProvider);
    final filters = ref.watch(purchaseFiltersProvider);

    void goToNewPurchase() => context.push(AppRoutes.newPurchase);

    return AppScreen(
      appBar: AppBar(
        title: const Text('Purchases'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.primary),
            tooltip: 'New Purchase',
            onPressed: goToNewPurchase,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryTile(
                  title: 'This Month',
                  value: AppFormat.rupees(summary.thisMonthAmount),
                  subtitle: '${summary.thisMonthBills} purchases',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryTile(
                  title: 'Total Purchases',
                  value: '${summary.totalBills}',
                  subtitle: AppFormat.rupees(summary.totalAmount),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (value) =>
                ref.read(purchaseFiltersProvider.notifier).setSearch(value),
            decoration: InputDecoration(
              hintText: 'Search by bill no. or supplier',
              prefixIcon:
                  const Icon(Icons.search, color: AppColors.textSecondary),
              suffixIcon: filters.search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close,
                          color: AppColors.textSecondary),
                      onPressed: () =>
                          ref.read(purchaseFiltersProvider.notifier).setSearch(''),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: suppliers.any((s) => s.id == filters.supplierId)
                      ? filters.supplierId
                      : 'All',
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Supplier Filter'),
                  items: [
                    const DropdownMenuItem(
                      value: 'All',
                      child: Text('All Suppliers'),
                    ),
                    for (final supplier in suppliers)
                      DropdownMenuItem(
                        value: supplier.id,
                        child: Text(supplier.name),
                      ),
                  ],
                  onChanged: (value) => ref
                      .read(purchaseFiltersProvider.notifier)
                      .setSupplier(value ?? 'All'),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => _openDateFilter(context, ref),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                  ),
                  icon: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    filters.dateFrom == null ? 'Date' : 'Date Set',
                  ),
                ),
              ),
            ],
          ),
          if (filters.dateFrom != null && filters.dateTo != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${filters.dateFrom!.day}/${filters.dateFrom!.month}/'
                    '${filters.dateFrom!.year}  -  '
                    '${filters.dateTo!.day}/${filters.dateTo!.month}/'
                    '${filters.dateTo!.year}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(purchaseFiltersProvider.notifier).setDateRange(),
                  child: const Text('Clear Dates'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${purchases.length} purchase'
                  '${purchases.length == 1 ? '' : 's'}',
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
                  onPressed: goToNewPurchase,
                  icon: const Icon(Icons.add, size: 18),
                  label: const FittedBox(
                    child: Text('New Purchase'),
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
          if (allPurchases.isEmpty)
            EmptyStateCard(
              icon: Icons.receipt_long_outlined,
              title: 'No Purchases Yet',
              message: 'Record your first purchase to keep stock in sync.',
              actionLabel: 'New Purchase',
              onAction: goToNewPurchase,
            )
          else if (purchases.isEmpty)
            EmptyStateCard(
              icon: Icons.filter_alt_off_outlined,
              title: 'No Matching Purchases',
              message: 'Try a different supplier, date range or bill number.',
              secondaryLabel: 'Reset Filters',
              onSecondary: () =>
                  ref.read(purchaseFiltersProvider.notifier).reset(),
            )
          else
            Column(
              children: [
                for (final purchase in purchases) ...[
                  PurchaseCard(
                    purchase: purchase,
                    onTap: () =>
                        context.push(AppRoutes.purchasePath(purchase.id)),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.blue,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
