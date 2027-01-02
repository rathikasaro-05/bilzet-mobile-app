import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../inventory/providers/products_provider.dart';
import '../models/purchase.dart';
import 'suppliers_provider.dart';

/// Search text, supplier and date range used on the Purchase History screen.
class PurchaseFilters {
  const PurchaseFilters({
    this.search = '',
    this.supplierId = 'All',
    this.dateFrom,
    this.dateTo,
  });

  final String search;
  final String supplierId;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  PurchaseFilters copyWith({
    String? search,
    String? supplierId,
    DateTime? dateFrom,
    bool clearDateFrom = false,
    DateTime? dateTo,
    bool clearDateTo = false,
  }) {
    return PurchaseFilters(
      search: search ?? this.search,
      supplierId: supplierId ?? this.supplierId,
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
    );
  }
}

/// In-memory purchase history. Starts empty; every bill is created at runtime.
final purchasesProvider =
    NotifierProvider<PurchasesNotifier, List<Purchase>>(PurchasesNotifier.new);

/// Active filters on the Purchase History screen.
final purchaseFiltersProvider =
    NotifierProvider<PurchaseFiltersNotifier, PurchaseFilters>(
        PurchaseFiltersNotifier.new);

/// Purchases matching search text, supplier and date range, newest first.
final filteredPurchasesProvider = Provider<List<Purchase>>((ref) {
  final purchases = ref.watch(purchasesProvider);
  final filters = ref.watch(purchaseFiltersProvider);
  final query = filters.search.trim().toLowerCase();

  return purchases.where((purchase) {
    if (filters.supplierId != 'All' &&
        purchase.supplierId != filters.supplierId) {
      return false;
    }
    if (filters.dateFrom != null &&
        _dayOf(purchase.date).isBefore(_dayOf(filters.dateFrom!))) {
      return false;
    }
    if (filters.dateTo != null &&
        _dayOf(purchase.date).isAfter(_dayOf(filters.dateTo!))) {
      return false;
    }
    if (query.isEmpty) return true;
    return purchase.billNo.toLowerCase().contains(query) ||
        purchase.supplierName.toLowerCase().contains(query);
  }).toList();
});

/// Purchase history for one supplier, newest first (used on Supplier Details).
final purchasesBySupplierProvider =
    Provider.family<List<Purchase>, String>((ref, supplierId) {
  return ref
      .watch(purchasesProvider)
      .where((purchase) => purchase.supplierId == supplierId)
      .toList();
});

/// Looks up one purchase by id.
final purchaseByIdProvider =
    Provider.family<Purchase?, String>((ref, id) {
  for (final purchase in ref.watch(purchasesProvider)) {
    if (purchase.id == id) return purchase;
  }
  return null;
});

/// Header totals for the Purchase History screen.
final purchaseSummaryProvider = Provider<
    ({
      int totalBills,
      double totalAmount,
      int thisMonthBills,
      double thisMonthAmount,
    })>(
  (ref) {
    final purchases = ref.watch(purchasesProvider);
    final now = DateTime.now();
    var totalAmount = 0.0;
    var thisMonthAmount = 0.0;
    var thisMonthBills = 0;
    for (final purchase in purchases) {
      totalAmount += purchase.totalAmount;
      if (purchase.date.year == now.year && purchase.date.month == now.month) {
        thisMonthBills++;
        thisMonthAmount += purchase.totalAmount;
      }
    }
    return (
      totalBills: purchases.length,
      totalAmount: totalAmount,
      thisMonthBills: thisMonthBills,
      thisMonthAmount: thisMonthAmount,
    );
  },
);

DateTime _dayOf(DateTime value) =>
    DateTime(value.year, value.month, value.day);

class PurchasesNotifier extends Notifier<List<Purchase>> {
  static int _counter = 0;

  String _newId() =>
      'pur-${DateTime.now().microsecondsSinceEpoch}-${++_counter}';

  String _nextBillNo() {
    var maxNumber = 0;
    for (final purchase in state) {
      final digits = purchase.billNo.replaceFirst(RegExp(r'^PUR-'), '');
      final number = int.tryParse(digits) ?? 0;
      if (number > maxNumber) maxNumber = number;
    }
    return 'PUR-${(maxNumber + 1).toString().padLeft(4, '0')}';
  }

  @override
  List<Purchase> build() => const [];

  /// Saves a purchase bill and increases stock for every line item.
  ///
  /// Returns the saved [Purchase] so the UI can open its details screen.
  /// Throws [ArgumentError] if the supplier or any line is invalid; in that
  /// case no stock is changed.
  Purchase savePurchase({
    required String supplierId,
    required List<PurchaseItem> items,
    required DateTime date,
    PurchaseType type = PurchaseType.purchase,
    String? notes,
  }) {
    final supplier =
        ref.read(suppliersProvider).where((s) => s.id == supplierId).firstOrNull;
    if (supplier == null) {
      throw ArgumentError('Please select a supplier');
    }
    if (items.isEmpty) {
      throw ArgumentError('Add at least one product');
    }
    final availableProducts = ref.read(productsProvider);
    for (final item in items) {
      if (item.quantity <= 0 || item.unitPrice <= 0) {
        throw ArgumentError('Enter valid quantity and purchase price');
      }
      if (!availableProducts.any((p) => p.id == item.productId)) {
        throw ArgumentError('A selected product no longer exists');
      }
    }

    final now = DateTime.now();
    final billNo = _nextBillNo();
    final purchase = Purchase(
      id: _newId(),
      billNo: billNo,
      supplierId: supplier.id,
      supplierName: supplier.name,
      date: date,
      type: type,
      items: List.unmodifiable(items),
      notes: notes == null || notes.trim().isEmpty ? null : notes.trim(),
      createdAt: now,
    );

    // Task 5: saving a purchase adds the purchased quantity to inventory.
    // Reuse the shared ProductsNotifier so Product Details -> Stock History
    // also shows this purchase with the bill number.
    final productsNotifier = ref.read(productsProvider.notifier);
    for (final item in items) {
      productsNotifier.stockIn(
        item.productId,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        referenceNo: billNo,
        remarks: 'Purchase from ${supplier.name}',
      );
    }

    state = [purchase, ...state];
    return purchase;
  }
}

class PurchaseFiltersNotifier extends Notifier<PurchaseFilters> {
  @override
  PurchaseFilters build() => const PurchaseFilters();

  void setSearch(String value) => state = state.copyWith(search: value);

  void setSupplier(String value) => state = state.copyWith(supplierId: value);

  void setDateRange({DateTime? from, DateTime? to}) => state = state.copyWith(
        dateFrom: from,
        clearDateFrom: from == null,
        dateTo: to,
        clearDateTo: to == null,
      );

  void reset() => state = const PurchaseFilters();
}
