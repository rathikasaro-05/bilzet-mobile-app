import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_router.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';

Finder fieldWithLabel(String label) {
  return find.ancestor(
    of: find.text(label),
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

Future<void> openRoute(WidgetTester tester, String route) async {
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
  testWidgets('Product List shows seeded products with price, stock and badges',
      (tester) async {
    await openRoute(tester, AppRoutes.products);

    expect(find.text('Products & Inventory'), findsOneWidget);
    expect(find.text('Aashirvaad Atta (5 kg)'), findsOneWidget);
    expect(find.text('₹245.00'), findsOneWidget);
    expect(find.text('42 kg'), findsOneWidget);
    expect(find.text('Low Stock'), findsWidgets);
    expect(find.text('Out of Stock'), findsWidgets);
  });

  testWidgets('Search filters products by name', (tester) async {
    await openRoute(tester, AppRoutes.products);

    await tester.enterText(find.byType(TextField).first, 'Tata Salt');
    await tester.pumpAndSettle();

    expect(find.text('Tata Salt (1 kg)'), findsOneWidget);
    expect(find.text('Aashirvaad Atta (5 kg)'), findsNothing);
  });

  testWidgets('Category sheet filters products by category', (tester) async {
    await openRoute(tester, AppRoutes.products);

    await tapText(tester, 'All Categories');
    await tapText(tester, 'Dairy');

    expect(find.text('Amul Taaza Milk (1 L)'), findsOneWidget);
    expect(find.text('Aashirvaad Atta (5 kg)'), findsNothing);
  });

  testWidgets('Low stock and out of stock tabs filter the list',
      (tester) async {
    await openRoute(tester, AppRoutes.products);

    // "Low stock" appears both as a tab and as badges, so use the tab text.
    await tapText(tester, 'Low stock');
    expect(find.text('Maggi Noodles (70 g)'), findsOneWidget);
    expect(find.text('Aashirvaad Atta (5 kg)'), findsNothing);

    // Tap the Out of Stock tab (the first match is the tab itself).
    await tester.tap(find.text('Out of Stock').first);
    await tester.pumpAndSettle();
    expect(find.text('Parle-G Biscuits (100 g)'), findsOneWidget);
    expect(find.text('Maggi Noodles (70 g)'), findsNothing);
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

  testWidgets('Empty product list shows a friendly empty state',
      (tester) async {
    await openRoute(tester, AppRoutes.products);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    final notifier = container.read(productsProvider.notifier);
    for (final product in container.read(productsProvider)) {
      notifier.deleteProduct(product.id);
    }
    await tester.pumpAndSettle();

    expect(find.text('No Products Yet'), findsOneWidget);
    expect(
      find.text('Add your first product to start managing your inventory.'),
      findsOneWidget,
    );
  });

  testWidgets('Dashboard Inventory Items card opens the Product List',
      (tester) async {
    await openRoute(tester, AppRoutes.dashboard);

    expect(find.text('Inventory Items'), findsOneWidget);
    await tapText(tester, 'Inventory Items');
    expect(find.text('Products & Inventory'), findsOneWidget);
  });
}
