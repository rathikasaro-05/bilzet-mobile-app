import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'helpers/inventory_test_helpers.dart';

/// End-to-end UI flow with no preloaded data: Add -> List -> Details ->
/// Stock In -> Stock Out error -> Edit -> Delete -> empty state.
void main() {
  /// Widget tests do not advance the snackbar timer, so earlier success
  /// messages remain on screen. Clear them before asserting the next one.
  Future<void> clearSnackBars(WidgetTester tester) async {
    ScaffoldMessenger.of(
      tester.element(find.byType(Scaffold)),
    ).clearSnackBars();
    await tester.pumpAndSettle();
  }

  testWidgets('Complete inventory flow from an empty app', (tester) async {
    await openRoute(tester, AppRoutes.dashboard);
    expect(find.text('Inventory Items'), findsOneWidget);

    await tapText(tester, 'Inventory Items');
    expect(find.text('No Products Yet'), findsOneWidget);

    // 1. Add Product through the form.
    await tester.tap(find.text('Add Product').first);
    await tester.pumpAndSettle();
    await enterInField(tester, 'Product Name', 'Demo Product');
    await tapText(tester, 'Category');
    await tapText(tester, 'Grocery');
    await tapText(tester, 'Unit');
    await tapText(tester, 'kg');
    await tapText(tester, 'GST Rate');
    await tapText(tester, '5%');
    await enterInField(tester, 'Selling Price', '100');
    await enterInField(tester, 'Purchase Price', '80');
    await enterInField(tester, 'Opening Stock', '20');
    await enterInField(tester, 'Minimum Stock Level', '5');
    await tapText(tester, 'Save Product');

    expect(find.text('Product added successfully'), findsOneWidget);
    expect(find.text('Demo Product'), findsOneWidget);
    expect(find.text('₹100.00'), findsOneWidget);
    expect(find.text('20 kg'), findsOneWidget);
    expect(find.text('In Stock'), findsOneWidget);

    // 2. Open Product Details.
    await tapText(tester, 'Demo Product');
    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Current Stock'), findsOneWidget);

    // 3. Stock In.
    await tapText(tester, 'Stock In');
    await enterInField(tester, 'Quantity', '10');
    await clearSnackBars(tester);
    await tapText(tester, 'Add Stock');
    expect(find.text('Stock added successfully'), findsOneWidget);
    expect(find.text('30 kg'), findsOneWidget);

    // 4. Stock Out beyond available stock shows an error.
    await tapText(tester, 'Stock Out');
    await enterInField(tester, 'Quantity', '50');
    await tapText(tester, 'Remove Stock');
    expect(
      find.text('Cannot remove 50. Only 30 kg available'),
      findsOneWidget,
    );
    expect(find.text('Current Stock: 30 kg'), findsOneWidget);

    // Valid Stock Out succeeds.
    await enterInField(tester, 'Quantity', '5');
    await clearSnackBars(tester);
    await tapText(tester, 'Remove Stock');
    expect(find.text('Stock removed successfully'), findsOneWidget);
    expect(find.text('25 kg'), findsOneWidget);

    // 5. Edit price.
    await tapText(tester, 'Edit Product');
    await enterInField(tester, 'Selling Price', '120');
    await clearSnackBars(tester);
    await tapText(tester, 'Save Changes');
    expect(find.text('Product updated successfully'), findsOneWidget);
    expect(find.text('₹120.00'), findsOneWidget);

    // 6. Delete with confirmation.
    await tapText(tester, 'Delete Product');
    await clearSnackBars(tester);
    await tapText(tester, 'Delete');
    expect(find.text('Product deleted successfully'), findsOneWidget);
    expect(find.text('No Products Yet'), findsOneWidget);
  });
}
