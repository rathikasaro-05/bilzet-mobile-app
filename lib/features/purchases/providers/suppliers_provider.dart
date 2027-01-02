import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/supplier.dart';

/// In-memory supplier list. Starts empty so the UI shows its empty state;
/// every supplier is created by the user at runtime.
final suppliersProvider =
    NotifierProvider<SuppliersNotifier, List<Supplier>>(SuppliersNotifier.new);

/// Search text used on the Supplier List screen (matches name or mobile).
final supplierSearchProvider =
    NotifierProvider<SupplierSearchNotifier, String>(SupplierSearchNotifier.new);

/// Suppliers matching the current search text, newest first.
final filteredSuppliersProvider = Provider<List<Supplier>>((ref) {
  final suppliers = ref.watch(suppliersProvider);
  final query = ref.watch(supplierSearchProvider).trim().toLowerCase();
  if (query.isEmpty) return suppliers;
  return suppliers
      .where(
        (supplier) =>
            supplier.name.toLowerCase().contains(query) ||
            supplier.phone.toLowerCase().contains(query),
      )
      .toList();
});

/// Looks up one supplier by id.
final supplierByIdProvider = Provider.family<Supplier?, String>((ref, id) {
  for (final supplier in ref.watch(suppliersProvider)) {
    if (supplier.id == id) return supplier;
  }
  return null;
});

class SupplierSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;

  void clear() => state = '';
}

class SuppliersNotifier extends Notifier<List<Supplier>> {
  static int _counter = 0;

  String _newId() =>
      's-${DateTime.now().microsecondsSinceEpoch}-${++_counter}';

  @override
  List<Supplier> build() => const [];

  /// Adds a supplier and returns its generated id.
  String addSupplier({
    required String name,
    required String phone,
    required String address,
    String? email,
    String? gstin,
  }) {
    final now = DateTime.now();
    final supplier = Supplier(
      id: _newId(),
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
      email: email == null || email.trim().isEmpty ? null : email.trim(),
      gstin: gstin == null || gstin.trim().isEmpty
          ? null
          : gstin.trim().toUpperCase(),
      createdAt: now,
      updatedAt: now,
    );
    state = [supplier, ...state];
    return supplier.id;
  }

  /// Updates an existing supplier while keeping its id and createdAt.
  void updateSupplier(
    String id, {
    required String name,
    required String phone,
    required String address,
    String? email,
    String? gstin,
  }) {
    final now = DateTime.now();
    state = [
      for (final supplier in state)
        if (supplier.id == id)
          supplier.copyWith(
            name: name.trim(),
            phone: phone.trim(),
            address: address.trim(),
            email: email == null || email.trim().isEmpty ? null : email.trim(),
            clearEmail: email == null || email.trim().isEmpty,
            gstin: gstin == null || gstin.trim().isEmpty
                ? null
                : gstin.trim().toUpperCase(),
            clearGstin: gstin == null || gstin.trim().isEmpty,
            updatedAt: now,
          )
        else
          supplier,
    ];
  }

  /// Deletes a supplier from app state (after user confirmation).
  void deleteSupplier(String id) {
    state = state.where((supplier) => supplier.id != id).toList();
  }
}
