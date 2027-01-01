import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'helpers/inventory_test_helpers.dart';

void main() {
  testWidgets('Product card opens Details with full information',
      (tester) async {
    await openRoute(tester, AppRoutes.products);
    addTestProduct(
      tester,
      name: 'Test Item A',
      hsnCode: '2501',
      openingStock: 50,
      minStockLevel: 10,
    );
    await tester.pumpAndSettle();

    await tapText(tester, 'Test Item A');

    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Current Stock'), findsOneWidget);
    expect(find.text('50 kg'), findsNWidgets(2));
    expect(find.text('₹30.00'), findsOneWidget);
    expect(find.text('₹26.00'), findsOneWidget);
    expect(find.text('5%'), findsOneWidget);
    expect(find.text('Minimum Stock Level'), findsWidgets);
    expect(find.text('Stock History'), findsOneWidget);
    expect(find.textContaining('Opening stock'), findsOneWidget);
  });

  testWidgets('Edit Product saves updated prices and stock with history entry',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A', openingStock: 50);
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id));
    await tester.pumpAndSettle();

    await tapText(tester, 'Edit Product');
    expect(find.text('Edit Product'), findsWidgets);

    final selling = tester.widget<TextFormField>(
      fieldWithLabel('Selling Price'),
    );
    expect(selling.controller!.text, '30.0');

    await enterInField(tester, 'Selling Price', '35');
    await enterInField(tester, 'Current Stock', '60');
    await tapText(tester, 'Save Changes');

    expect(find.text('Product updated successfully'), findsOneWidget);
    expect(find.text('₹35.00'), findsOneWidget);
    expect(find.text('60 kg'), findsOneWidget);
    expect(find.textContaining('Stock adjusted while editing product'),
        findsOneWidget);
  });

  testWidgets('Edit Product rejects negative prices and stock', (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A');
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id, '/edit'));
    await tester.pumpAndSettle();

    await enterInField(tester, 'Selling Price', '-1');
    await enterInField(tester, 'Current Stock', '-5');
    await tapText(tester, 'Save Changes');

    expect(find.text('Selling Price must be greater than 0'), findsOneWidget);
    expect(find.text('Current Stock cannot be negative'), findsOneWidget);
  });

  testWidgets('Delete dialog Cancel keeps the product', (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A');
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id));
    await tester.pumpAndSettle();

    await tapText(tester, 'Delete Product');
    expect(find.text('Delete product?'), findsOneWidget);
    expect(
      find.text(
        'Are you sure you want to delete Test Item A? '
        'This action cannot be undone.',
      ),
      findsOneWidget,
    );

    await tapText(tester, 'Cancel');
    expect(find.text('Test Item A'), findsOneWidget);
  });

  testWidgets('Delete dialog Delete removes product and returns to list',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.products);
    final id = addTestProduct(tester, name: 'Test Item A');
    await tester.pumpAndSettle();
    router.go(AppRoutes.productPath(id));
    await tester.pumpAndSettle();

    await tapText(tester, 'Delete Product');
    await tapText(tester, 'Delete');

    expect(find.text('Product deleted successfully'), findsOneWidget);
    expect(find.text('Products & Inventory'), findsOneWidget);
    expect(find.text('Test Item A'), findsNothing);
    expect(find.text('No Products Yet'), findsOneWidget);
  });

  testWidgets('Opening a missing product shows a friendly message',
      (tester) async {
    await openRoute(tester, '/products/does-not-exist');
    expect(find.text('Product Not Found'), findsOneWidget);
  });
}
