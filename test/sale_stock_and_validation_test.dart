import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'package:bilzet_mobile_app/features/inventory/models/product.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';
import 'package:bilzet_mobile_app/features/purchases/models/purchase.dart';
import 'package:bilzet_mobile_app/features/purchases/validators/purchase_validators.dart';
import 'helpers/inventory_test_helpers.dart';
import 'helpers/purchases_test_helpers.dart';

void main() {
  group('Purchase and Supplier validation rules', () {
    test('supplier name, phone, email, GSTIN and address', () {
      expect(PurchaseValidators.supplierName(''), 'Supplier Name is required');
      expect(
        PurchaseValidators.supplierName('A'),
        'Supplier Name must be at least 2 characters',
      );
      expect(PurchaseValidators.supplierName('Test Supplier'), isNull);

      expect(
        PurchaseValidators.phone('12345'),
        'Enter a valid 10-digit mobile number',
      );
      expect(PurchaseValidators.phone('+91 98765 43210'), isNull);

      expect(PurchaseValidators.email(''), isNull);
      expect(
        PurchaseValidators.email('bad'),
        'Enter a valid email address',
      );
      expect(PurchaseValidators.email('a@b.com'), isNull);

      expect(PurchaseValidators.gstin(''), isNull);
      expect(
        PurchaseValidators.gstin('SHORT'),
        'GSTIN must be 15 alphanumeric characters',
      );
      expect(PurchaseValidators.gstin('33AABCS1234F1Z5'), isNull);

      expect(PurchaseValidators.address('12'),
          'Address must be at least 5 characters');
      expect(PurchaseValidators.address('12 Market Road'), isNull);
    });

    test('purchase quantity and price reject invalid numbers', () {
      expect(PurchaseValidators.quantity('0'),
          'Quantity must be greater than 0');
      expect(PurchaseValidators.quantity('-3'),
          'Quantity must be greater than 0');
      expect(PurchaseValidators.quantity('2.5'),
          'Enter a whole number for Quantity');
      expect(PurchaseValidators.quantity('4'), isNull);

      expect(PurchaseValidators.unitPrice('abc'),
          'Enter a valid number for Purchase Price');
      expect(PurchaseValidators.unitPrice('-1'),
          'Purchase Price must be greater than 0');
      expect(PurchaseValidators.unitPrice('25.50'), isNull);
    });
  });

  testWidgets('Task 7: saving a bill lowers stock and blocks excess quantity',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final productId = addTestProduct(
      tester,
      name: 'Test Item A',
      openingStock: 20,
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);

    // Exceeding available stock is blocked with a friendly message.
    expect(
      notifier.validateSaleLines([
        const SaleStockLine(productId: 'missing', quantity: 1),
      ]),
      'Selected product no longer exists',
    );
    expect(
      notifier.validateSaleLines([
        SaleStockLine(productId: productId, quantity: 0),
      ]),
      'Quantity must be greater than 0',
    );
    expect(
      notifier.validateSaleLines([
        SaleStockLine(productId: productId, quantity: 21),
      ]),
      'Cannot sell 21 kg of Test Item A. Only 20 kg available',
    );
    // Nothing changed by failed validation.
    expect(
      container.read(productByIdProvider(productId))!.currentStock,
      20,
    );

    // Duplicate lines for the same product are summed before validation.
    expect(
      notifier.validateSaleLines([
        SaleStockLine(productId: productId, quantity: 12),
        SaleStockLine(productId: productId, quantity: 9),
      ]),
      isNotNull,
    );

    // Valid sale reduces stock atomically and records bill reference.
    final reduced = notifier.reduceStockForSale(
      [SaleStockLine(productId: productId, quantity: 7)],
      billNo: 'INV-0001',
    );
    expect(reduced, isTrue);
    var product = container.read(productByIdProvider(productId))!;
    expect(product.currentStock, 13);
    expect(product.movements.first.type, StockMovementType.stockOut);
    expect(product.movements.first.quantity, 7);
    expect(product.movements.first.referenceNo, 'INV-0001');

    // Selling exact remaining stock makes it Out of Stock, never negative.
    expect(
      notifier.reduceStockForSale(
        [
          SaleStockLine(productId: productId, quantity: 10),
          SaleStockLine(productId: productId, quantity: 4),
        ],
        billNo: 'INV-0002',
      ),
      isFalse,
    );
    expect(
      notifier.reduceStockForSale(
        [SaleStockLine(productId: productId, quantity: 13)],
        billNo: 'INV-0002',
      ),
      isTrue,
    );
    product = container.read(productByIdProvider(productId))!;
    expect(product.currentStock, 0);
    expect(product.status, StockStatus.outOfStock);
    router.go(AppRoutes.products);
    await tester.pumpAndSettle();
    expect(find.text('Out of Stock'), findsWidgets);
  });

  testWidgets('New purchase screens fit a small phone without overflow',
      (tester) async {
    const smallPhone = Size(320, 568);
    final router = await openRoute(
      tester,
      AppRoutes.suppliers,
      surfaceSize: smallPhone,
    );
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
          quantity: 2,
          unitPrice: 30,
          gstRate: 5,
        ),
      ],
    );
    await tester.pumpAndSettle();

    for (final route in [
      AppRoutes.suppliers,
      AppRoutes.addSupplier,
      AppRoutes.supplierPath(supplierId),
      AppRoutes.supplierPath(supplierId, '/edit'),
      AppRoutes.purchases,
      AppRoutes.newPurchase,
      AppRoutes.purchasePath(purchase.id),
    ]) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow on $route');
      router.go(AppRoutes.suppliers);
      await tester.pumpAndSettle();
    }
  });
}
