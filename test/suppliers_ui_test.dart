import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/router/app_routes.dart';
import 'package:bilzet_mobile_app/features/purchases/providers/suppliers_provider.dart';
import 'helpers/inventory_test_helpers.dart';
import 'helpers/purchases_test_helpers.dart';

void main() {
  testWidgets('Fresh Supplier List shows friendly empty state', (tester) async {
    await openRoute(tester, AppRoutes.suppliers);

    expect(find.text('Suppliers'), findsOneWidget);
    expect(find.text('No Suppliers Yet'), findsOneWidget);
    expect(
      find.text('Add your first supplier to start purchasing products.'),
      findsOneWidget,
    );
    expect(find.text('0 suppliers'), findsOneWidget);
  });

  testWidgets('Add Supplier validates required fields and formats',
      (tester) async {
    await openRoute(tester, AppRoutes.addSupplier);

    await tapText(tester, 'Save Supplier');
    expect(find.text('Supplier Name is required'), findsOneWidget);
    expect(find.text('Mobile number is required'), findsOneWidget);
    expect(find.text('Address is required'), findsOneWidget);

    await enterInField(tester, 'Supplier Name', 'A');
    await enterInField(tester, 'Phone Number', '12345');
    await enterInField(tester, 'Email', 'not-an-email');
    await enterInField(tester, 'GSTIN', 'SHORT');
    await enterInField(tester, 'Address', 'abc');
    await tapText(tester, 'Save Supplier');

    expect(
      find.text('Supplier Name must be at least 2 characters'),
      findsOneWidget,
    );
    expect(
      find.text('Enter a valid 10-digit mobile number'),
      findsOneWidget,
    );
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('GSTIN must be 15 alphanumeric characters'),
      findsOneWidget,
    );
    expect(find.text('Address must be at least 5 characters'), findsOneWidget);
  });

  testWidgets('Add Supplier saves and appears in the Supplier List',
      (tester) async {
    await openRoute(tester, AppRoutes.addSupplier);

    await enterInField(tester, 'Supplier Name', 'Test Supplier');
    await enterInField(tester, 'Phone Number', '9876543210');
    await enterInField(tester, 'Email', 'contact@example.com');
    await enterInField(tester, 'GSTIN', '33AABCS1234F1Z5');
    await enterInField(tester, 'Address', '12 Market Road, Madurai');
    await tapText(tester, 'Save Supplier');

    expect(find.text('Supplier added successfully'), findsOneWidget);
    expect(find.text('Test Supplier'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('1 supplier'), findsOneWidget);
  });

  testWidgets('Search filters suppliers by name or mobile', (tester) async {
    await openRoute(tester, AppRoutes.suppliers);
    addTestSupplier(tester, name: 'First Vendor', phone: '9876543210');
    addTestSupplier(tester, name: 'Second Vendor', phone: '9444011223');
    await tester.pumpAndSettle();

    final search = find.byType(TextField).first;
    await tester.enterText(search, 'Second');
    await tester.pumpAndSettle();
    expect(find.text('Second Vendor'), findsOneWidget);
    expect(find.text('First Vendor'), findsNothing);

    await tester.enterText(search, '9876543210');
    await tester.pumpAndSettle();
    expect(find.text('First Vendor'), findsOneWidget);
    expect(find.text('Second Vendor'), findsNothing);

    await tester.enterText(search, 'does-not-exist');
    await tester.pumpAndSettle();
    expect(find.text('No Matching Suppliers'), findsOneWidget);
    await tapText(tester, 'Clear Search');
    expect(find.text('First Vendor'), findsOneWidget);
    expect(find.text('Second Vendor'), findsOneWidget);
  });

  testWidgets('Edit Supplier pre-fills values and updates the list',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.suppliers);
    final id = addTestSupplier(tester, name: 'Old Name', phone: '9876543210');
    await tester.pumpAndSettle();
    router.go(AppRoutes.supplierPath(id, '/edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Supplier'), findsWidgets);
    final nameField = tester.widget<TextFormField>(
      fieldWithLabel('Supplier Name'),
    );
    expect(nameField.controller!.text, 'Old Name');

    await enterInField(tester, 'Supplier Name', 'Updated Name');
    await enterInField(tester, 'Phone Number', '9444011223');
    await tapText(tester, 'Update Supplier');

    expect(find.text('Supplier updated successfully'), findsOneWidget);
    expect(find.text('Updated Name'), findsOneWidget);
    expect(find.text('9444011223'), findsOneWidget);
    expect(find.text('Old Name'), findsNothing);
  });

  testWidgets('Supplier Details shows contact info and purchase history',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.suppliers);
    final id = addTestSupplier(
      tester,
      name: 'Contact Vendor',
      phone: '9876543210',
      email: 'vendor@example.com',
      gstin: '33AABCS1234F1Z5',
      address: '12 Market Road, Madurai',
    );
    addTestProduct(tester, name: 'Test Item A');
    await tester.pumpAndSettle();
    router.go(AppRoutes.supplierPath(id));
    await tester.pumpAndSettle();

    expect(find.text('Supplier Details'), findsOneWidget);
    expect(find.text('Contact Vendor'), findsOneWidget);
    expect(find.text('vendor@example.com'), findsOneWidget);
    expect(find.text('33AABCS1234F1Z5'), findsOneWidget);
    expect(find.text('12 Market Road, Madurai'), findsWidgets);
    expect(find.text('No Purchases Yet'), findsOneWidget);
    expect(find.text('New Purchase'), findsOneWidget);
  });

  testWidgets('Delete supplier from details returns to empty state',
      (tester) async {
    final router = await openRoute(tester, AppRoutes.suppliers);
    final id = addTestSupplier(tester, name: 'Temporary Vendor');
    await tester.pumpAndSettle();
    router.go(AppRoutes.supplierPath(id));
    await tester.pumpAndSettle();

    await tapText(tester, 'Delete Supplier');
    expect(find.text('Delete supplier?'), findsOneWidget);
    await tapText(tester, 'Delete');

    expect(find.text('Supplier deleted successfully'), findsOneWidget);
    expect(find.text('No Suppliers Yet'), findsOneWidget);
  });

  testWidgets('Editing or opening a missing supplier shows friendly message',
      (tester) async {
    await openRoute(tester, '/suppliers/does-not-exist');
    expect(find.text('Supplier Not Found'), findsOneWidget);

    await openRoute(tester, '/suppliers/does-not-exist/edit');
    expect(find.text('Supplier Not Found'), findsOneWidget);
    await tapText(tester, 'Back to Suppliers');
    expect(find.text('Suppliers'), findsOneWidget);
  });

  testWidgets('Dashboard Suppliers card opens the Supplier List',
      (tester) async {
    await openRoute(tester, AppRoutes.dashboard);
    expect(find.text('Suppliers'), findsOneWidget);
    await tapText(tester, 'Suppliers');
    expect(find.text('No Suppliers Yet'), findsOneWidget);
  });

  testWidgets('Dashboard Purchases card opens Purchase History',
      (tester) async {
    await openRoute(tester, AppRoutes.dashboard);
    expect(find.text('Purchases'), findsOneWidget);
    await tapText(tester, 'Purchases');
    expect(find.text('No Purchases Yet'), findsOneWidget);
  });

  testWidgets('Supplier List search state can be cleared via provider',
      (tester) async {
    await openRoute(tester, AppRoutes.suppliers);
    addTestSupplier(tester, name: 'Alpha Vendor');
    addTestSupplier(tester, name: 'Beta Vendor');
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    container.read(supplierSearchProvider.notifier).set('Alpha');
    await tester.pumpAndSettle();
    expect(find.text('Alpha Vendor'), findsOneWidget);
    expect(find.text('Beta Vendor'), findsNothing);

    container.read(supplierSearchProvider.notifier).clear();
    await tester.pumpAndSettle();
    expect(find.text('Beta Vendor'), findsOneWidget);
  });
}
