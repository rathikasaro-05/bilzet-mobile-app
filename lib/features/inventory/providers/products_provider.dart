import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';

/// Which stock tab is active on the Product List screen.
enum StockFilter { all, lowStock, outOfStock }

/// Search text, selected category and stock tab for the Product List.
class ProductFilters {
  const ProductFilters({
    this.search = '',
    this.category = 'All',
    this.stockFilter = StockFilter.all,
  });

  final String search;
  final String category;
  final StockFilter stockFilter;

  ProductFilters copyWith({
    String? search,
    String? category,
    StockFilter? stockFilter,
  }) {
    return ProductFilters(
      search: search ?? this.search,
      category: category ?? this.category,
      stockFilter: stockFilter ?? this.stockFilter,
    );
  }
}

/// Holds the app's in-memory product list (no database or backend yet).
///
/// Riverpod 3 uses `Notifier` + `NotifierProvider`. Every mutation builds a
/// new list, so screens watching [productsProvider] rebuild automatically.
final productsProvider =
    NotifierProvider<ProductsNotifier, List<Product>>(ProductsNotifier.new);

/// Search/category/stock-tab state for the Product List.
final productFiltersProvider = NotifierProvider<
    ProductFiltersNotifier, ProductFilters>(ProductFiltersNotifier.new);

/// Products matching the current search text, category and stock tab.
final filteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider);
  final filters = ref.watch(productFiltersProvider);
  final query = filters.search.trim().toLowerCase();

  return products.where((product) {
    if (filters.category != 'All' && product.category != filters.category) {
      return false;
    }
    switch (filters.stockFilter) {
      case StockFilter.lowStock:
        if (!product.isLowStock) return false;
      case StockFilter.outOfStock:
        if (!product.isOutOfStock) return false;
      case StockFilter.all:
        break;
    }
    if (query.isEmpty) return true;
    return product.name.toLowerCase().contains(query) ||
        product.category.toLowerCase().contains(query) ||
        (product.hsnCode ?? '').toLowerCase().contains(query);
  }).toList();
});

/// Number of products in each category, keyed by category name.
final categoryCountsProvider = Provider<Map<String, int>>((ref) {
  final products = ref.watch(productsProvider);
  final counts = <String, int>{
    for (final category in ProductCategories.list) category: 0,
  };
  for (final product in products) {
    counts[product.category] = (counts[product.category] ?? 0) + 1;
  }
  return counts;
});

/// Header badge counts: total, low stock and out of stock.
final stockSummaryProvider = Provider<({int total, int lowStock, int outOfStock})>(
    (ref) {
  final products = ref.watch(productsProvider);
  var lowStock = 0;
  var outOfStock = 0;
  for (final product in products) {
    if (product.isOutOfStock) {
      outOfStock++;
    } else if (product.isLowStock) {
      lowStock++;
    }
  }
  return (total: products.length, lowStock: lowStock, outOfStock: outOfStock);
});

/// Looks up a single product by its id.
final productByIdProvider = Provider.family<Product?, String>((ref, id) {
  final products = ref.watch(productsProvider);
  for (final product in products) {
    if (product.id == id) return product;
  }
  return null;
});

class ProductsNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() => List.unmodifiable(_seedProducts);

  /// Adds a new product and returns its generated id.
  String addProduct({
    required String name,
    required String category,
    required String unit,
    String? hsnCode,
    required double purchasePrice,
    required double sellingPrice,
    required double gstRate,
    required int openingStock,
    required int minStockLevel,
  }) {
    final now = DateTime.now();
    final id = _newId();
    final product = Product(
      id: id,
      name: name,
      category: category,
      unit: unit,
      hsnCode: hsnCode,
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      gstRate: gstRate,
      openingStock: openingStock,
      currentStock: openingStock,
      minStockLevel: minStockLevel,
      movements: openingStock > 0
          ? [
              StockMovement(
                id: '$id-opening',
                type: StockMovementType.stockIn,
                quantity: openingStock,
                remarks: 'Opening stock',
                createdAt: now,
              ),
            ]
          : const [],
      createdAt: now,
      updatedAt: now,
    );
    state = [product, ...state];
    return id;
  }

  /// Edits product details. If [currentStock] is supplied and differs from the
  /// stored value, a matching adjustment movement is added to Stock History.
  void updateProduct(
    String id, {
    required String name,
    required String category,
    required String unit,
    String? hsnCode,
    required double purchasePrice,
    required double sellingPrice,
    required double gstRate,
    required int minStockLevel,
    int? currentStock,
  }) {
    final now = DateTime.now();
    state = [
      for (final product in state)
        if (product.id == id) ...[
          _withStockAdjustment(
            product.copyWith(
              name: name,
              category: category,
              unit: unit,
              hsnCode: hsnCode,
              clearHsnCode: hsnCode == null || hsnCode.isEmpty,
              purchasePrice: purchasePrice,
              sellingPrice: sellingPrice,
              gstRate: gstRate,
              minStockLevel: minStockLevel,
              currentStock: currentStock == null
                  ? null
                  : _neverNegative(currentStock),
              updatedAt: now,
            ),
            previousStock: product.currentStock,
            now: now,
          ),
        ] else
          product,
    ];
  }

  /// Records a Stock In/Out movement when an edit changed the stock count.
  static Product _withStockAdjustment(
    Product updated, {
    required int previousStock,
    required DateTime now,
  }) {
    final difference = updated.currentStock - previousStock;
    if (difference == 0) return updated;

    final movement = StockMovement(
      id: _newId(),
      type: difference > 0
          ? StockMovementType.stockIn
          : StockMovementType.stockOut,
      quantity: difference.abs(),
      remarks: 'Stock adjusted while editing product',
      createdAt: now,
    );
    return updated.copyWith(movements: [movement, ...updated.movements]);
  }

  /// Removes a product from the in-memory list (after user confirmation).
  void deleteProduct(String id) {
    state = state.where((product) => product.id != id).toList();
  }

  /// Sets the minimum stock level used to highlight low-stock items.
  /// Negative levels are clamped to zero.
  void updateMinStockLevel(String id, int minStockLevel) {
    final safeLevel = _neverNegative(minStockLevel);
    state = [
      for (final product in state)
        if (product.id == id)
          product.copyWith(
            minStockLevel: safeLevel,
            updatedAt: DateTime.now(),
          )
        else
          product,
    ];
  }

  /// Adds stock and records a "Stock In" movement.
  void stockIn(
    String id, {
    required int quantity,
    double? unitPrice,
    String? referenceNo,
    String? remarks,
  }) {
    if (quantity <= 0) return;
    final now = DateTime.now();
    state = [
      for (final product in state)
        if (product.id == id) ...[
          product.copyWith(
            currentStock: product.currentStock + quantity,
            updatedAt: now,
            movements: [
              StockMovement(
                id: _newId(),
                type: StockMovementType.stockIn,
                quantity: quantity,
                unitPrice: unitPrice,
                referenceNo: referenceNo,
                remarks: remarks,
                createdAt: now,
              ),
              ...product.movements,
            ],
          ),
        ] else
          product,
    ];
  }

  /// Removes stock and records a "Stock Out" movement.
  /// Never removes more than the available quantity, so stock is never negative
  /// and Stock History always matches the real stock change.
  void stockOut(
    String id, {
    required int quantity,
    String? remarks,
  }) {
    if (quantity <= 0) return;
    final now = DateTime.now();
    state = [
      for (final product in state)
        if (product.id == id)
          _applyStockOut(
            product,
            quantity: quantity,
            remarks: remarks,
            now: now,
          )
        else
          product,
    ];
  }

  static Product _applyStockOut(
    Product product, {
    required int quantity,
    required String? remarks,
    required DateTime now,
  }) {
    final removed = quantity > product.currentStock
        ? product.currentStock
        : quantity;
    if (removed <= 0) return product;

    return product.copyWith(
      currentStock: product.currentStock - removed,
      updatedAt: now,
      movements: [
        StockMovement(
          id: _newId(),
          type: StockMovementType.stockOut,
          quantity: removed,
          remarks: remarks,
          createdAt: now,
        ),
        ...product.movements,
      ],
    );
  }

  /// Safety net: stock quantity can never drop below zero.
  static int _neverNegative(int value) => value < 0 ? 0 : value;

  static int _counter = 0;

  static String _newId() =>
      'p-${DateTime.now().microsecondsSinceEpoch}-${++_counter}';

  /// Sample items from the BILZET UI reference so the list, search, filters
  /// and low-stock badges are immediately demo-able. In-memory only.
  static final List<Product> _seedProducts = [
    Product(
      id: 'seed-atta',
      name: 'Aashirvaad Atta (5 kg)',
      category: 'Grocery',
      unit: 'kg',
      hsnCode: '1101',
      purchasePrice: 210,
      sellingPrice: 245,
      gstRate: 5,
      openingStock: 50,
      currentStock: 42,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 20),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-oil',
      name: 'Fortune Sunflower Oil (1 L)',
      category: 'Grocery',
      unit: 'L',
      hsnCode: '1512',
      purchasePrice: 145,
      sellingPrice: 165,
      gstRate: 5,
      openingStock: 30,
      currentStock: 18,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 20),
      updatedAt: DateTime(2026, 12, 29),
    ),
    Product(
      id: 'seed-milk',
      name: 'Amul Taaza Milk (1 L)',
      category: 'Dairy',
      unit: 'L',
      hsnCode: '0401',
      purchasePrice: 54,
      sellingPrice: 62,
      gstRate: 5,
      openingStock: 40,
      currentStock: 28,
      minStockLevel: 12,
      createdAt: DateTime(2026, 12, 21),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-maggi',
      name: 'Maggi Noodles (70 g)',
      category: 'Snacks & Foods',
      unit: 'pcs',
      hsnCode: '1902',
      purchasePrice: 11,
      sellingPrice: 14,
      gstRate: 5,
      openingStock: 30,
      currentStock: 6,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 21),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-salt',
      name: 'Tata Salt (1 kg)',
      category: 'Grocery',
      unit: 'kg',
      hsnCode: '2501',
      purchasePrice: 26,
      sellingPrice: 30,
      gstRate: 5,
      openingStock: 50,
      currentStock: 50,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 22),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-parle',
      name: 'Parle-G Biscuits (100 g)',
      category: 'Snacks & Foods',
      unit: 'pcs',
      hsnCode: '1905',
      purchasePrice: 8,
      sellingPrice: 10,
      gstRate: 5,
      openingStock: 24,
      currentStock: 0,
      minStockLevel: 12,
      createdAt: DateTime(2026, 12, 22),
      updatedAt: DateTime(2026, 12, 28),
    ),
    Product(
      id: 'seed-coke',
      name: 'Coca-Cola (500 ml)',
      category: 'Beverages',
      unit: 'ml',
      hsnCode: '2202',
      purchasePrice: 32,
      sellingPrice: 40,
      gstRate: 18,
      openingStock: 36,
      currentStock: 24,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 23),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-butter',
      name: 'Amul Butter (100 g)',
      category: 'Dairy',
      unit: 'pcs',
      hsnCode: '0405',
      purchasePrice: 52,
      sellingPrice: 60,
      gstRate: 5,
      openingStock: 20,
      currentStock: 8,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 23),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-surf',
      name: 'Surf Excel Matic (1 kg)',
      category: 'Home Care',
      unit: 'kg',
      hsnCode: '3402',
      purchasePrice: 135,
      sellingPrice: 160,
      gstRate: 18,
      openingStock: 20,
      currentStock: 15,
      minStockLevel: 8,
      createdAt: DateTime(2026, 12, 24),
      updatedAt: DateTime(2026, 12, 29),
    ),
    Product(
      id: 'seed-dettol',
      name: 'Dettol Soap (100 g)',
      category: 'Personal Care',
      unit: 'pcs',
      hsnCode: '3401',
      purchasePrice: 38,
      sellingPrice: 45,
      gstRate: 5,
      openingStock: 24,
      currentStock: 4,
      minStockLevel: 10,
      createdAt: DateTime(2026, 12, 24),
      updatedAt: DateTime(2026, 12, 30),
    ),
    Product(
      id: 'seed-redbull',
      name: 'Red Bull (250 ml)',
      category: 'Beverages',
      unit: 'ml',
      hsnCode: '2202',
      purchasePrice: 105,
      sellingPrice: 125,
      gstRate: 18,
      openingStock: 18,
      currentStock: 0,
      minStockLevel: 6,
      createdAt: DateTime(2026, 12, 25),
      updatedAt: DateTime(2026, 12, 27),
    ),
    Product(
      id: 'seed-tea',
      name: 'Tata Tea Gold (500 g)',
      category: 'Beverages',
      unit: 'g',
      hsnCode: '0902',
      purchasePrice: 215,
      sellingPrice: 250,
      gstRate: 5,
      openingStock: 25,
      currentStock: 20,
      minStockLevel: 8,
      createdAt: DateTime(2026, 12, 25),
      updatedAt: DateTime(2026, 12, 30),
    ),
  ];
}

class ProductFiltersNotifier extends Notifier<ProductFilters> {
  @override
  ProductFilters build() => const ProductFilters();

  void setSearch(String value) =>
      state = state.copyWith(search: value);

  void setCategory(String value) =>
      state = state.copyWith(category: value);

  void setStockFilter(StockFilter value) =>
      state = state.copyWith(stockFilter: value);

  void reset() => state = const ProductFilters();
}
