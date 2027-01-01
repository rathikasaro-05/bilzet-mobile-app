import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_router.dart';
import 'package:bilzet_mobile_app/features/inventory/providers/products_provider.dart';

/// Finds the TextFormField whose label matches [label], including optional
/// fields rendered as "<label> (Optional)".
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

/// Pumps the app at [route] and returns its GoRouter so a test can navigate
/// further without creating a second ProviderScope (which would reset state).
Future<GoRouter> openRoute(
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
  return router;
}

/// Adds one product directly to Riverpod state for test setup.
/// Returns the generated product id so tests can open its detail/edit routes.
String addTestProduct(
  WidgetTester tester, {
  required String name,
  String category = 'Grocery',
  String unit = 'kg',
  String? hsnCode,
  double sellingPrice = 30,
  double purchasePrice = 26,
  double gstRate = 5,
  int openingStock = 50,
  int minStockLevel = 10,
}) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold)),
  );
  return container.read(productsProvider.notifier).addProduct(
        name: name,
        category: category,
        unit: unit,
        hsnCode: hsnCode,
        sellingPrice: sellingPrice,
        purchasePrice: purchasePrice,
        gstRate: gstRate,
        openingStock: openingStock,
        minStockLevel: minStockLevel,
      );
}
