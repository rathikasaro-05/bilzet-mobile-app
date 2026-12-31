import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_router.dart';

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
  testWidgets('Product card opens Details with full information',
      (tester) async {
    await openRoute(tester, AppRoutes.products);

    await tapText(tester, 'Tata Salt (1 kg)');

    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Current Stock'), findsOneWidget);
    // Current Stock and Opening Stock are both 50 kg for this sample product.
    expect(find.text('50 kg'), findsNWidgets(2));
    expect(find.text('₹30.00'), findsOneWidget);
    expect(find.text('₹26.00'), findsOneWidget);
    expect(find.text('5%'), findsOneWidget);
    expect(find.text('Minimum Stock Level'), findsWidgets);
    expect(find.text('Stock History'), findsOneWidget);
  });

  testWidgets('Edit Product saves updated prices and stock with history entry',
      (tester) async {
    await openRoute(tester, AppRoutes.productPath('seed-salt'));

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
    await openRoute(tester, AppRoutes.productPath('seed-salt', '/edit'));

    await enterInField(tester, 'Selling Price', '-1');
    await enterInField(tester, 'Current Stock', '-5');
    await tapText(tester, 'Save Changes');

    expect(find.text('Selling Price must be greater than 0'), findsOneWidget);
    expect(find.text('Current Stock cannot be negative'), findsOneWidget);
  });

  testWidgets('Delete dialog Cancel keeps the product', (tester) async {
    await openRoute(tester, AppRoutes.productPath('seed-salt'));

    await tapText(tester, 'Delete Product');
    expect(find.text('Delete product?'), findsOneWidget);
    expect(
      find.text(
        'Are you sure you want to delete Tata Salt (1 kg)? '
        'This action cannot be undone.',
      ),
      findsOneWidget,
    );

    await tapText(tester, 'Cancel');
    expect(find.text('Tata Salt (1 kg)'), findsOneWidget);
  });

  testWidgets('Delete dialog Delete removes product and returns to list',
      (tester) async {
    await openRoute(tester, AppRoutes.productPath('seed-salt'));

    await tapText(tester, 'Delete Product');
    await tapText(tester, 'Delete');

    expect(find.text('Product deleted successfully'), findsOneWidget);
    expect(find.text('Products & Inventory'), findsOneWidget);
    expect(find.text('Tata Salt (1 kg)'), findsNothing);
  });

  testWidgets('Opening a missing product shows a friendly message',
      (tester) async {
    await openRoute(tester, '/products/does-not-exist');
    expect(find.text('Product Not Found'), findsOneWidget);
  });
}
