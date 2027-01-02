import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/features/purchases/models/purchase.dart';
import 'package:bilzet_mobile_app/features/purchases/providers/purchases_provider.dart';
import 'package:bilzet_mobile_app/features/purchases/providers/suppliers_provider.dart';

/// Adds a supplier directly to Riverpod state for test setup.
String addTestSupplier(
  WidgetTester tester, {
  required String name,
  String phone = '9876543210',
  String address = 'Market Road, Madurai',
  String? email,
  String? gstin,
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold)),
  );
  return container.read(suppliersProvider.notifier).addSupplier(
        name: name,
        phone: phone,
        address: address,
        email: email,
        gstin: gstin,
      );
}

/// Records a purchase directly through the provider (stock is increased too).
Purchase addTestPurchase(
  WidgetTester tester, {
  required String supplierId,
  required List<PurchaseItem> items,
  DateTime? date,
  PurchaseType type = PurchaseType.purchase,
  String? notes,
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold)),
  );
  return container.read(purchasesProvider.notifier).savePurchase(
        supplierId: supplierId,
        items: items,
        date: date ?? DateTime.now(),
        type: type,
        notes: notes,
      );
}

/// Widget tests do not advance snackbar timers, so queued messages can hide
/// the one a test wants to assert. Call this before tapping a save button.
Future<void> clearSnackBars(WidgetTester tester) async {
  ScaffoldMessenger.of(
    tester.element(find.byType(Scaffold)),
  ).clearSnackBars();
  await tester.pumpAndSettle();
}
