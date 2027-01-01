import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'package:bilzet_mobile_app/features/inventory/models/product.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';
import 'package:bilzet_mobile_app/features/inventory/validators/product_validators.dart';
import 'helpers/inventory_test_helpers.dart';

void main() {
  group('Shared validation rules', () {
    test('names reject empty and too-short values', () {
      expect(ProductValidators.name('   '), 'Product name is required');
      expect(
        ProductValidators.name('A'),
        'Product name must be at least 2 characters',
      );
      expect(ProductValidators.name('Test Item'), isNull);
    });

    test('prices reject non-numbers, zero and negatives', () {
      expect(ProductValidators.price('', 'Selling Price'),
          'Selling Price is required');
      expect(ProductValidators.price('abc', 'Selling Price'),
          'Enter a valid number for Selling Price');
      expect(ProductValidators.price('0', 'Selling Price'),
          'Selling Price must be greater than 0');
      expect(ProductValidators.price('-5', 'Purchase Price'),
          'Purchase Price must be greater than 0');
      expect(ProductValidators.price('12.50', 'Selling Price'), isNull);
    });

    test('stock quantities reject fractions and negatives', () {
      expect(ProductValidators.nonNegativeQuantity('', 'Opening Stock'),
          'Opening Stock is required');
      expect(ProductValidators.nonNegativeQuantity('2.5', 'Opening Stock'),
          'Enter a whole number for Opening Stock');
      expect(ProductValidators.nonNegativeQuantity('-1', 'Opening Stock'),
          'Opening Stock cannot be negative');
      expect(ProductValidators.nonNegativeQuantity('0', 'Opening Stock'), isNull);
      expect(ProductValidators.positiveQuantity('0', 'Quantity'),
          'Quantity must be greater than 0');
      expect(ProductValidators.positiveQuantity('3', 'Quantity'), isNull);
    });

    test('HSN is optional but must be 4 to 8 digits', () {
      expect(ProductValidators.hsnCode(''), isNull);
      expect(ProductValidators.hsnCode('123'),
          'HSN code must be 4 to 8 digits');
      expect(ProductValidators.hsnCode('12ab'),
          'HSN code must be 4 to 8 digits');
      expect(ProductValidators.hsnCode('2501'), isNull);
    });
  });

  testWidgets('Provider never allows negative stock or minimum level',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    final emptyId = addTestProduct(
      tester,
      name: 'Empty Item',
      unit: 'pcs',
      openingStock: 0,
      minStockLevel: 10,
    );
    final stockedId = addTestProduct(
      tester,
      name: 'Stocked Item',
      openingStock: 50,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);

    notifier.stockOut(emptyId, quantity: 999);
    var empty = container.read(productByIdProvider(emptyId))!;
    expect(empty.currentStock, 0);
    expect(empty.movements, isEmpty);

    notifier.stockIn(stockedId, quantity: -10);
    expect(
      container.read(productByIdProvider(stockedId))!.currentStock,
      50,
    );

    notifier.updateMinStockLevel(stockedId, -5);
    expect(
      container.read(productByIdProvider(stockedId))!.minStockLevel,
      0,
    );
  });

  testWidgets('Low stock triggers when current stock equals minimum level',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(
      tester,
      name: 'Boundary Item',
      openingStock: 50,
      minStockLevel: 10,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);

    notifier.updateMinStockLevel(id, 50);
    final boundary = container.read(productByIdProvider(id))!;
    expect(boundary.currentStock, 50);
    expect(boundary.isLowStock, isTrue);
    expect(boundary.status, StockStatus.lowStock);

    notifier.updateMinStockLevel(id, 49);
    expect(
      container.read(productByIdProvider(id))!.status,
      StockStatus.inStock,
    );
  });

  testWidgets('Empty Low stock and Out of Stock tabs show friendly messages',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(tester, name: 'Healthy Item', openingStock: 50);
    await tester.pumpAndSettle();

    await tapText(tester, 'Low stock');
    expect(find.text('No Low Stock Products'), findsOneWidget);
    expect(
      find.text('Great! Every product is above its minimum stock level.'),
      findsOneWidget,
    );

    await tapText(tester, 'Out of Stock');
    expect(find.text('No Out of Stock Products'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);
  });

  testWidgets('Add Product validates whitespace name and HSN digits',
      (tester) async {
    await openRoute(tester, AppRoutes.addProduct);

    await enterInField(tester, 'Product Name', '    ');
    await enterInField(tester, 'HSN Code', '12ab');
    await tapText(tester, 'Save Product');

    expect(find.text('Product name is required'), findsOneWidget);
    expect(find.text('HSN code must be 4 to 8 digits'), findsOneWidget);
  });

  testWidgets('Edit missing product shows friendly empty state',
      (tester) async {
    await openRoute(tester, '/products/gone/edit');

    expect(find.text('Product Not Found'), findsOneWidget);
    expect(
      find.text('This product may have been deleted.'),
      findsOneWidget,
    );
    await tapText(tester, 'Back to Products');
    expect(find.text('Products & Inventory'), findsOneWidget);
  });

  testWidgets('Inventory screens render on a small phone without overflow',
      (tester) async {
    const smallPhone = Size(320, 568);
    final router = await openRoute(
      tester,
      AppRoutes.products,
      surfaceSize: smallPhone,
    );
    final id = addTestProduct(tester, name: 'Test Item A');
    await tester.pumpAndSettle();

    for (final route in [
      AppRoutes.products,
      AppRoutes.addProduct,
      AppRoutes.productPath(id),
      AppRoutes.productPath(id, '/edit'),
      AppRoutes.productPath(id, '/stock-in'),
      AppRoutes.productPath(id, '/stock-out'),
    ]) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow on $route');
      // Re-open the list to keep ProviderScope.state consistent between routes.
      if (route != AppRoutes.products) {
        router.go(AppRoutes.products);
        await tester.pumpAndSettle();
      }
    }
  });
}
