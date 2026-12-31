import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_router.dart';
import 'package:bilzet_mobile_app/features/inventory/models/product.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';
import 'package:bilzet_mobile_app/features/inventory/validators/product_validators.dart';

Finder fieldWithLabel(String label) {
  return find.ancestor(
    of: find.byWidgetPredicate(
      (widget) => widget is Text &&
          (widget.data == label || widget.data == '$label (Optional)'),
    ),
    matching: find.byType(TextFormField),
  );
}

Future<void> enterInField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final finder = fieldWithLabel(label);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.enterText(finder, value);
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openRoute(
  WidgetTester tester,
  String route, {
  Size surfaceSize = const Size(390, 844),
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(child: BilzetApp(router: router)),
  );
  await tester.pumpAndSettle();
  router.go(route);
  await tester.pumpAndSettle();
}

void main() {
  group('Shared validation rules', () {
    test('names reject empty and too-short values', () {
      expect(ProductValidators.name('   '), 'Product name is required');
      expect(
        ProductValidators.name('A'),
        'Product name must be at least 2 characters',
      );
      expect(ProductValidators.name('Tata Salt'), isNull);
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
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);

    notifier.stockOut('seed-parle', quantity: 999);
    var parle = container.read(productByIdProvider('seed-parle'))!;
    expect(parle.currentStock, 0);
    expect(parle.movements, isEmpty);

    notifier.stockIn('seed-salt', quantity: -10);
    expect(
      container.read(productByIdProvider('seed-salt'))!.currentStock,
      50,
    );

    notifier.updateMinStockLevel('seed-salt', -5);
    expect(
      container.read(productByIdProvider('seed-salt'))!.minStockLevel,
      0,
    );
  });

  testWidgets('Low stock triggers when current stock equals minimum level',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);

    notifier.updateMinStockLevel('seed-salt', 50);
    final salt = container.read(productByIdProvider('seed-salt'))!;
    expect(salt.currentStock, 50);
    expect(salt.isLowStock, isTrue);
    expect(salt.status, StockStatus.lowStock);

    notifier.updateMinStockLevel('seed-salt', 49);
    expect(
      container.read(productByIdProvider('seed-salt'))!.status,
      StockStatus.inStock,
    );
  });

  testWidgets('Empty Low stock and Out of Stock tabs show friendly messages',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);
    for (final product in container.read(productsProvider)) {
      notifier.updateMinStockLevel(product.id, 0);
      if (product.currentStock <= 0) {
        notifier.stockIn(product.id, quantity: 10);
      }
    }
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

    for (final route in [
      AppRoutes.products,
      AppRoutes.addProduct,
      AppRoutes.productPath('seed-salt'),
      AppRoutes.productPath('seed-salt', '/edit'),
      AppRoutes.productPath('seed-salt', '/stock-in'),
      AppRoutes.productPath('seed-salt', '/stock-out'),
    ]) {
      await openRoute(tester, route, surfaceSize: smallPhone);
      expect(tester.takeException(), isNull, reason: 'Overflow on $route');
    }
  });
}
