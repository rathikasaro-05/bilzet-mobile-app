import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';
import 'helpers/inventory_test_helpers.dart';

void main() {
  testWidgets('Stock In increases stock and records a movement',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A', openingStock: 50);
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id, '/stock-in'));
    await tester.pumpAndSettle();

    expect(find.text('Stock In (Add Stock)'), findsOneWidget);
    expect(find.text('Current Stock: 50 kg'), findsOneWidget);

    await enterInField(tester, 'Quantity', '12');
    await enterInField(tester, 'Purchase Price', '27');
    await enterInField(tester, 'Bill / Reference No.', 'PI-1001');
    await enterInField(tester, 'Remarks', 'Supplier purchase');
    await tapText(tester, 'Add Stock');

    expect(find.text('Stock added successfully'), findsOneWidget);
    expect(find.text('62 kg'), findsOneWidget);
    expect(find.textContaining('Stock In  •  12'), findsOneWidget);
    expect(find.textContaining('Supplier purchase'), findsOneWidget);
    expect(find.textContaining('Ref: PI-1001'), findsOneWidget);
  });

  testWidgets('Stock Out decreases stock and records a movement',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A', openingStock: 50);
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id, '/stock-out'));
    await tester.pumpAndSettle();

    expect(find.text('Stock Out'), findsWidgets);
    expect(find.text('Current Stock: 50 kg'), findsOneWidget);

    await enterInField(tester, 'Quantity', '8');
    await enterInField(tester, 'Remarks', 'Counter sale');
    await tapText(tester, 'Remove Stock');

    expect(find.text('Stock removed successfully'), findsOneWidget);
    expect(find.text('42 kg'), findsOneWidget);
    expect(find.textContaining('Stock Out  •  8'), findsOneWidget);
    expect(find.textContaining('Counter sale'), findsOneWidget);
  });

  testWidgets('Stock Out rejects zero, negative and more than available',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(
      tester,
      name: 'Test Item B',
      unit: 'pcs',
      openingStock: 6,
      minStockLevel: 10,
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id, '/stock-out'));
    await tester.pumpAndSettle();

    await enterInField(tester, 'Quantity', '0');
    await tapText(tester, 'Remove Stock');
    expect(find.text('Quantity must be greater than 0'), findsOneWidget);

    await enterInField(tester, 'Quantity', '-3');
    await tapText(tester, 'Remove Stock');
    expect(find.text('Quantity must be greater than 0'), findsOneWidget);

    await enterInField(tester, 'Quantity', '7');
    await tapText(tester, 'Remove Stock');
    expect(
      find.text('Cannot remove 7. Only 6 pcs available'),
      findsOneWidget,
    );
    expect(find.text('Current Stock: 6 pcs'), findsOneWidget);
  });

  testWidgets('Removing exact available stock sets status to Out of Stock',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(
      tester,
      name: 'Test Item B',
      unit: 'pcs',
      openingStock: 6,
      minStockLevel: 10,
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id, '/stock-out'));
    await tester.pumpAndSettle();

    await enterInField(tester, 'Quantity', '6');
    await tapText(tester, 'Remove Stock');

    expect(find.text('0 pcs'), findsOneWidget);
    expect(find.text('Out of Stock'), findsWidgets);
  });

  testWidgets('Stock In validates optional purchase price', (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A', openingStock: 50);
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id, '/stock-in'));
    await tester.pumpAndSettle();

    await enterInField(tester, 'Quantity', '5');
    await enterInField(tester, 'Purchase Price', '-10');
    await tapText(tester, 'Add Stock');

    expect(find.text('Purchase Price cannot be negative'), findsOneWidget);
    expect(find.text('Current Stock: 50 kg'), findsOneWidget);
  });

  testWidgets('Updating minimum stock level changes low-stock filter',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A', openingStock: 50);
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id));
    await tester.pumpAndSettle();

    expect(find.text('In Stock'), findsOneWidget);

    await tapText(tester, 'Update');
    expect(find.text('Minimum Stock Level'), findsWidgets);

    final dialogField = fieldWithLabel('Minimum Stock Level').last;
    await tester.ensureVisible(dialogField);
    await tester.enterText(dialogField, '60');
    await tapText(tester, 'Save');

    expect(find.text('Minimum stock level updated'), findsOneWidget);
    expect(find.text('Low Stock'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    expect(container.read(stockSummaryProvider).lowStock, 1);
  });

  testWidgets('Low-stock banner in Product List opens Low stock filter',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(
      tester,
      name: 'Low Item',
      openingStock: 4,
      minStockLevel: 10,
    );
    await tester.pumpAndSettle();

    final summary = find.textContaining('products at or below minimum stock');
    expect(summary, findsOneWidget);
    await tapText(tester, 'View');

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    expect(
      container.read(productFiltersProvider).stockFilter,
      StockFilter.lowStock,
    );
    expect(find.text('Low Item'), findsOneWidget);
  });
}
