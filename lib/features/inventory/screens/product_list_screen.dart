import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_screen.dart';
import '../models/product.dart';
import '../providers/products_provider.dart';
import '../widgets/product_card.dart';

/// Products & Inventory home screen: search, category filter, stock tabs,
/// low-stock summary and the list of products.
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(productFiltersProvider).search;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategorySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _CategoryFilterSheet(),
    );
  }

  void _goToAddProduct() => context.push(AppRoutes.addProduct);

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final filtered = ref.watch(filteredProductsProvider);
    final filters = ref.watch(productFiltersProvider);
    final summary = ref.watch(stockSummaryProvider);

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.dashboard),
        ),
        title: const Text('Products & Inventory'),
        centerTitle: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search by product name / category / HSN.
          TextField(
            controller: _searchController,
            onChanged: (value) =>
                ref.read(productFiltersProvider.notifier).setSearch(value),
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        ref.read(productFiltersProvider.notifier).setSearch('');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          // Category selector + Add Product action.
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _openCategorySheet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.category_outlined,
                            color: AppColors.blue, size: 19),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            filters.category == 'All'
                                ? 'All Categories'
                                : filters.category,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down,
                            color: AppColors.textSecondary, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 150,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _goToAddProduct,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Product'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // All / Low stock / Out of stock tabs.
          Row(
            children: [
              Expanded(
                child: _SummaryTab(
                  label: 'All',
                  count: summary.total,
                  isSelected: filters.stockFilter == StockFilter.all,
                  accent: AppColors.blue,
                  onTap: () => ref
                      .read(productFiltersProvider.notifier)
                      .setStockFilter(StockFilter.all),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryTab(
                  label: 'Low stock',
                  count: summary.lowStock,
                  isSelected: filters.stockFilter == StockFilter.lowStock,
                  accent: AppColors.warning,
                  onTap: () => ref
                      .read(productFiltersProvider.notifier)
                      .setStockFilter(StockFilter.lowStock),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryTab(
                  label: 'Out of Stock',
                  count: summary.outOfStock,
                  isSelected: filters.stockFilter == StockFilter.outOfStock,
                  accent: AppColors.danger,
                  onTap: () => ref
                      .read(productFiltersProvider.notifier)
                      .setStockFilter(StockFilter.outOfStock),
                ),
              ),
            ],
          ),
          if (summary.lowStock > 0 &&
              filters.stockFilter != StockFilter.lowStock) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () => ref
                  .read(productFiltersProvider.notifier)
                  .setStockFilter(StockFilter.lowStock),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${summary.lowStock} products at or below minimum stock',
                        style: const TextStyle(
                          color: AppColors.warning,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Text(
                      'View',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            _EmptyProductsState(
              hasAnyProducts: products.isNotEmpty,
              stockFilter: filters.stockFilter,
              category: filters.category,
              onAdd: _goToAddProduct,
              onReset: () {
                _searchController.clear();
                ref.read(productFiltersProvider.notifier).reset();
              },
            )
          else
            Column(
              children: [
                for (final product in filtered)
                  ProductCard(
                    product: product,
                    onTap: () =>
                        context.push(AppRoutes.productPath(product.id)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? accent.withValues(alpha: 0.12) : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? accent : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: isSelected ? accent : AppColors.primary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? accent : AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with "All Categories" and per-category product counts.
class _CategoryFilterSheet extends ConsumerWidget {
  const _CategoryFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(categoryCountsProvider);
    final selected = ref.watch(productFiltersProvider).category;

    void pick(String category) {
      ref.read(productFiltersProvider.notifier).setCategory(category);
      Navigator.pop(context);
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Categories',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    ref.read(productFiltersProvider.notifier).reset();
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _CategoryTile(
              label: 'All Categories',
              count: counts.values.fold(0, (sum, value) => sum + value),
              isSelected: selected == 'All',
              onTap: () => pick('All'),
            ),
            for (final category in ProductCategories.list)
              _CategoryTile(
                label: category,
                count: counts[category] ?? 0,
                isSelected: selected == category,
                onTap: () => pick(category),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      tileColor: isSelected
          ? AppColors.blue.withValues(alpha: 0.08)
          : AppColors.white,
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.blue : AppColors.primary,
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: Text(
        '($count)',
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
    );
  }
}

/// Friendly empty state for both "no products yet" and "no filter matches".
class _EmptyProductsState extends StatelessWidget {
  const _EmptyProductsState({
    required this.hasAnyProducts,
    required this.stockFilter,
    required this.category,
    required this.onAdd,
    required this.onReset,
  });

  final bool hasAnyProducts;
  final StockFilter stockFilter;
  final String category;
  final VoidCallback onAdd;
  final VoidCallback onReset;

  String get _title {
    if (!hasAnyProducts) return 'No Products Yet';
    return switch (stockFilter) {
      StockFilter.lowStock => 'No Low Stock Products',
      StockFilter.outOfStock => 'No Out of Stock Products',
      StockFilter.all => 'No Matching Products',
    };
  }

  String get _message {
    if (!hasAnyProducts) {
      return 'Add your first product to start managing your inventory.';
    }
    return switch (stockFilter) {
      StockFilter.lowStock =>
        'Great! Every product is above its minimum stock level.',
      StockFilter.outOfStock => 'Great! Every product is currently in stock.',
      StockFilter.all => category == 'All'
          ? 'Try a different search or clear your filters.'
          : 'No products found in $category. Try another category or clear filters.',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              hasAnyProducts
                  ? stockFilter == StockFilter.lowStock ||
                          stockFilter == StockFilter.outOfStock
                      ? Icons.check_circle_outline
                      : Icons.search_off_rounded
                  : Icons.inventory_2_outlined,
              color: AppColors.blue,
              size: 34,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          hasAnyProducts
              ? OutlinedButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Reset Filters'),
                )
              : ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Product'),
                ),
        ],
      ),
    );
  }
}
