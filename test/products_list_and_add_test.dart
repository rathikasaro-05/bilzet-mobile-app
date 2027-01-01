import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';
import 'helpers/inventory_test_helpers.dart';

void main() {
  testWidgets('Fresh app starts with an empty inventory and friendly CTA',
      (tester) async {
    await openRoute(tester, AppRoutes.products);

    expect(find.text('Products & Inventory'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    expect(find.text('No Products Yet'), findsOneWidget);
    expect(
      find.text('Add your first product to start managing your inventory.'),
      findsOneWidget,
    );
  });

  testWidgets('Product List shows price, stock and status badges',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(tester, name: 'Test Item A', openingStock: 42, minStockLevel: 10);
    addTestProduct(tester, name: 'Test Item B', openingStock: 6, minStockLevel: 10);
    addTestProduct(
      tester,
      name: 'Test Item C',
      unit: 'pcs',
      openingStock: 0,
      minStockLevel: 10,
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Item A'), findsOneWidget);
    expect(find.text('₹30.00'), findsWidgets);
    expect(find.text('42 kg'), findsOneWidget);
    expect(find.text('In Stock'), findsWidgets);
    expect(find.text('Low Stock'), findsWidgets);
    expect(find.text('Out of Stock'), findsWidgets);
  });

  testWidgets('Search filters products by name', (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(tester, name: 'Alpha Product');
    addTestProduct(tester, name: 'Beta Product');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Alpha');
    await tester.pumpAndSettle();

    expect(find.text('Alpha Product'), findsOneWidget);
    expect(find.text('Beta Product'), findsNothing);
  });

  testWidgets('Category sheet filters products by category', (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(tester, name: 'Dairy Item', category: 'Dairy', unit: 'L');
    addTestProduct(tester, name: 'Grocery Item', category: 'Grocery');
    await tester.pumpAndSettle();

    await tapText(tester, 'All Categories');
    await tapText(tester, 'Dairy');

    expect(find.text('Dairy Item'), findsOneWidget);
    expect(find.text('Grocery Item'), findsNothing);
  });

  testWidgets('Low stock and out of stock tabs filter the list',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(tester, name: 'Healthy Item', openingStock: 40);
    addTestProduct(tester, name: 'Low Item', openingStock: 4, minStockLevel: 10);
    addTestProduct(
      tester,
      name: 'Empty Item',
      unit: 'pcs',
      openingStock: 0,
      minStockLevel: 10,
    );
    await tester.pumpAndSettle();

    await tapText(tester, 'Low stock');
    expect(find.text('Low Item'), findsOneWidget);
    expect(find.text('Healthy Item'), findsNothing);

    await tester.tap(find.text('Out of Stock').first);
    await tester.pumpAndSettle();
    expect(find.text('Empty Item'), findsOneWidget);
    expect(find.text('Low Item'), findsNothing);
  });

  testWidgets('Add Product validates all required and numeric fields',
      (tester) async {
    await openRoute(tester, AppRoutes.addProduct);

    await tapText(tester, 'Save Product');

    expect(find.text('Product name is required'), findsOneWidget);
    expect(find.text('Please select a category'), findsOneWidget);
    expect(find.text('Please select a unit'), findsOneWidget);
    expect(find.text('Please select a GST rate'), findsOneWidget);
    expect(find.text('Selling Price is required'), findsOneWidget);
    expect(find.text('Purchase Price is required'), findsOneWidget);

    await enterInField(tester, 'Product Name', 'Test Biscuit');
    await enterInField(tester, 'Selling Price', '-5');
    await enterInField(tester, 'Purchase Price', 'abc');
    await enterInField(tester, 'Opening Stock', '-2');
    await enterInField(tester, 'Minimum Stock Level', '3.5');
    await tapText(tester, 'Save Product');

    expect(find.text('Selling Price must be greater than 0'), findsOneWidget);
    expect(
      find.text('Enter a valid number for Purchase Price'),
      findsOneWidget,
    );
    expect(find.text('Opening Stock cannot be negative'), findsOneWidget);
    expect(
      find.text('Enter a whole number for Minimum Stock Level'),
      findsOneWidget,
    );
  });

  testWidgets('Add Product saves a new product into the Product List',
      (tester) async {
    await openRoute(tester, AppRoutes.addProduct);

    await enterInField(tester, 'Product Name', 'Test Biscuit');
    await tapText(tester, 'Category');
    await tapText(tester, 'Snacks & Foods');
    await tapText(tester, 'Unit');
    await tapText(tester, 'pcs');
    await tapText(tester, 'GST Rate');
    await tapText(tester, '5%');
    await enterInField(tester, 'Selling Price', '25');
    await enterInField(tester, 'Purchase Price', '18');
    await enterInField(tester, 'Opening Stock', '40');
    await enterInField(tester, 'Minimum Stock Level', '8');
    await tapText(tester, 'Save Product');

    expect(find.text('Product added successfully'), findsOneWidget);
    expect(find.text('Test Biscuit'), findsOneWidget);
    expect(find.text('₹25.00'), findsOneWidget);
    expect(find.text('40 pcs'), findsOneWidget);
  });

  testWidgets('Deleting the last product restores the empty state',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(tester, name: 'Only Product');
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);
    for (final product in container.read(productsProvider)) {
      notifier.deleteProduct(product.id);
    }
    await tester.pumpAndSettle();

    expect(find.text('No Products Yet'), findsOneWidget);
    expect(find.text('Only Product'), findsNothing);
  });

  testWidgets('Dashboard Inventory Items card opens the Product List',
      (tester) async {
    await openRoute(tester, AppRoutes.dashboard);

    expect(find.text('Inventory Items'), findsOneWidget);
    await tapText(tester, 'Inventory Items');
    expect(find.text('Products & Inventory'), findsOneWidget);
  });
}
