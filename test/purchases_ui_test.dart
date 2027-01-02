import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';
import 'package:bilzet_mobile_app/features/purchases/models/purchase.dart';
import 'package:bilzet_mobile_app/features/purchases/providers/purchases_provider.dart';
import 'helpers/inventory_test_helpers.dart';
import 'helpers/purchases_test_helpers.dart';

void main() {
  testWidgets('Fresh Purchase History shows empty state and zero totals',
      (tester) async {
    await openRoute(tester, AppRoutes.purchases);

    expect(find.text('Purchases'), findsOneWidget);
    expect(find.text('No Purchases Yet'), findsOneWidget);
    expect(
      find.text('Record your first purchase to keep stock in sync.'),
      findsOneWidget,
    );
    expect(find.text('₹0.00'), findsWidgets);
    expect(find.text('0 purchases'), findsWidgets);
  });

  testWidgets('New Purchase shows empty states without suppliers or products',
      (tester) async {
    await openRoute(tester, AppRoutes.newPurchase);

    expect(find.text('No Suppliers Yet'), findsOneWidget);
    expect(find.text('No Products Yet'), findsOneWidget);
    expect(find.text('Confirm Purchase'), findsOneWidget);
  });

  testWidgets('Confirming a purchase increases stock and shows details',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.purchases);
    final supplierId = addTestSupplier(tester, name: 'Test Supplier');
    final productId = addTestProduct(
      tester,
      name: 'Test Item A',
      purchasePrice: 20,
      gstRate: 5,
      openingStock: 50,
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.newPurchase);
    await tester.pumpAndSettle();

    // 1. Select supplier.
    await tapText(tester, 'Tap to choose a supplier');
    await tapText(tester, 'Test Supplier');
    expect(find.text('Test Supplier'), findsOneWidget);

    // 2. Add a product line from the shared Product List.
    await tapText(tester, 'Add Product');
    await tapText(tester, 'Test Item A');
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('Purchase Price'), findsOneWidget);

    await enterInField(tester, 'Quantity', '4');
    await enterInField(tester, 'Purchase Price', '25');
    expect(find.text('₹105.00'), findsWidgets);

    // 3. Confirm and verify stock increase + success banner.
    await clearSnackBars(tester);
    await tapText(tester, 'Confirm Purchase');

    expect(
      find.text(
        'Purchase Completed! Stock has been updated successfully '
        'in your inventory',
      ),
      findsWidgets,
    );
    expect(find.text('PUR-0001'), findsOneWidget);
    expect(find.text('Updated Stock'), findsOneWidget);
    expect(find.text('Current Stock: 54 kg'), findsOneWidget);
    expect(find.text('+4 kg'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final product = container.read(productByIdProvider(productId))!;
    expect(product.currentStock, 54);
    expect(product.movements.first.referenceNo, 'PUR-0001');
    expect(product.movements.first.unitPrice, 25);
    expect(
      container.read(purchasesBySupplierProvider(supplierId)).length,
      1,
    );

    // 4. Back to Purchase History.
    await tapText(tester, 'Back to Purchases');
    expect(find.text('PUR-0001'), findsOneWidget);
    expect(find.text('This Month'), findsOneWidget);
    expect(find.text('₹105.00'), findsWidgets);
  });

  testWidgets('Purchase Details shows items, GST, total and supplier link',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.purchases);
    final supplierId = addTestSupplier(tester, name: 'Test Supplier');
    final productId = addTestProduct(tester, name: 'Test Item A');
    final purchase = addTestPurchase(
      tester,
      supplierId: supplierId,
      items: [
        PurchaseItem(
          productId: productId,
          productName: 'Test Item A',
          unit: 'kg',
          quantity: 3,
          unitPrice: 40,
          gstRate: 5,
        ),
      ],
      notes: 'Monthly restock',
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.purchasePath(purchase.id));
    await tester.pumpAndSettle();

    expect(find.text('Purchase Details'), findsOneWidget);
    expect(find.text('PUR-0001'), findsOneWidget);
    expect(find.text('Test Supplier'), findsOneWidget);
    expect(find.text('Purchase (Stock In)'), findsOneWidget);
    expect(find.text('Notes: Monthly restock'), findsOneWidget);
    expect(find.text('3 kg × ₹40.00  •  GST 5%'), findsOneWidget);
    expect(find.text('₹120.00'), findsOneWidget);
    expect(find.text('₹6.00'), findsWidgets);
    expect(find.text('₹126.00'), findsWidgets);
    expect(find.text('Current Stock: 53 kg'), findsOneWidget);

    await tapText(tester, 'View Supplier');
    expect(find.text('Supplier Details'), findsOneWidget);
    expect(find.text('PUR-0001'), findsOneWidget);
  });

  testWidgets('Purchase filters search by bill no, supplier and date range',
      (tester) async {
    await openRoute(tester, AppRoutes.purchases);
    final supplierA = addTestSupplier(tester, name: 'First Vendor');
    final supplierB = addTestSupplier(
      tester,
      name: 'Second Vendor',
      phone: '9444011223',
    );
    final productId = addTestProduct(tester, name: 'Test Item A');
    addTestPurchase(
      tester,
      supplierId: supplierA,
      items: [
        PurchaseItem(
          productId: productId,
          productName: 'Test Item A',
          unit: 'kg',
          quantity: 2,
          unitPrice: 10,
          gstRate: 0,
        ),
      ],
      date: DateTime(2026, 12, 10),
    );
    addTestPurchase(
      tester,
      supplierId: supplierB,
      items: [
        PurchaseItem(
          productId: productId,
          productName: 'Test Item A',
          unit: 'kg',
          quantity: 5,
          unitPrice: 10,
          gstRate: 0,
        ),
      ],
      date: DateTime(2027, 1, 2),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 purchases'), findsWidgets);
    expect(find.text('PUR-0001'), findsOneWidget);
    expect(find.text('PUR-0002'), findsOneWidget);

    // Search by bill number.
    final search = find.byType(TextField).first;
    await tester.enterText(search, 'PUR-0002');
    await tester.pumpAndSettle();
    expect(find.text('PUR-0002'), findsWidgets);
    expect(find.text('PUR-0001'), findsNothing);

    // Search by supplier name.
    await tester.enterText(search, 'First Vendor');
    await tester.pumpAndSettle();
    expect(find.text('PUR-0001'), findsOneWidget);
    expect(find.text('PUR-0002'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    // Supplier dropdown filter.
    await tester.tap(find.text('All Suppliers'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Second Vendor');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    expect(
      container.read(filteredPurchasesProvider).map((p) => p.billNo).toList(),
      ['PUR-0002'],
    );

    // Date range filter.
    container.read(purchaseFiltersProvider.notifier).reset();
    container
        .read(purchaseFiltersProvider.notifier)
        .setDateRange(from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 31));
    await tester.pumpAndSettle();
    expect(find.text('Clear Dates'), findsOneWidget);
    expect(
      container.read(filteredPurchasesProvider).map((p) => p.billNo).toList(),
      ['PUR-0001'],
    );

    // No matching filter state + reset.
    container.read(purchaseFiltersProvider.notifier).setSearch('none');
    await tester.pumpAndSettle();
    expect(find.text('No Matching Purchases'), findsOneWidget);
    await tapText(tester, 'Reset Filters');
    expect(find.text('PUR-0001'), findsOneWidget);
    expect(find.text('PUR-0002'), findsOneWidget);
  });

  testWidgets('Purchase Details shows friendly missing-bill state',
      (tester) async {
    await openRoute(tester, '/purchases/does-not-exist');
    expect(find.text('Purchase Not Found'), findsOneWidget);
    await tapText(tester, 'Back to Purchases');
    expect(find.text('Purchases'), findsOneWidget);
  });

  testWidgets('Confirm Purchase validates supplier and product selection',
      (tester) async {
    await openRoute(tester, AppRoutes.newPurchase);
    await tapText(tester, 'Confirm Purchase');
    expect(find.text('Please select a supplier'), findsOneWidget);
    expect(find.text('Add at least one product'), findsNothing);
  });
}
