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

/// Opens the app and navigates directly to one route (bypasses auth for
/// focused onboarding tests). Each test gets a fresh ProviderScope.
Future<void> openRoute(WidgetTester tester, String route) async {
  // A fresh router per test ensures no navigation state leaks between tests.
  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(child: BilzetApp(router: router)),
  );
  await tester.pumpAndSettle();
  router.go(route);
  await tester.pumpAndSettle();
}

Future<void> completeStep1(WidgetTester tester) async {
  await enterInField(tester, 'Business Name', 'Rathika General Stores');
  await enterInField(tester, 'Owner Name', 'Rathika Saravanan');
  await enterInField(tester, 'Mobile Number', '9876543210');
  await tapText(tester, 'Continue');
}

Future<void> completeStep3(WidgetTester tester) async {
  await enterInField(tester, 'Address Line 1', '12 Main Street');
  await enterInField(tester, 'State', 'Tamil Nadu');
  await enterInField(tester, 'District', 'Madurai');
  await enterInField(tester, 'Pincode', '625001');
  await tapText(tester, 'Continue');
}

void main() {
  testWidgets('All 5 onboarding steps lead to the Dashboard', (tester) async {
    await openRoute(tester, AppRoutes.businessInfo);
    expect(find.text('Step 1 of 5'), findsOneWidget);

    await completeStep1(tester);
    expect(find.text('Step 2 of 5'), findsOneWidget);

    await tapText(tester, 'Retail Shop');
    await tapText(tester, 'Continue');
    expect(find.text('Step 3 of 5'), findsOneWidget);

    await completeStep3(tester);
    expect(find.text('Step 4 of 5'), findsOneWidget);

    await tapText(tester, "I don't have GSTIN");
    await tapText(tester, 'Continue');
    expect(find.text('Step 5 of 5'), findsOneWidget);
    expect(find.text("You're all set, Rathika General Stores!"), findsOneWidget);

    await tapText(tester, 'Start 14-Day Free Trial');
    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('Going Back preserves Step 1 values via Riverpod',
      (tester) async {
    await openRoute(tester, AppRoutes.businessInfo);
    await completeStep1(tester);
    expect(find.text('Step 2 of 5'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 5'), findsOneWidget);
    final field = tester.widget<TextFormField>(
      fieldWithLabel('Business Name'),
    );
    expect(field.controller!.text, 'Rathika General Stores');
  });

  testWidgets('Business type must be selected to continue', (tester) async {
    await openRoute(tester, AppRoutes.businessType);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );

    await tapText(tester, 'Supermarket');
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );

    await tapText(tester, 'Continue');
    expect(find.text('Step 3 of 5'), findsOneWidget);
  });

  testWidgets('Address validates the 6-digit pincode', (tester) async {
    await openRoute(tester, AppRoutes.businessAddress);
    await enterInField(tester, 'Address Line 1', '12 Main Street');
    await enterInField(tester, 'State', 'Tamil Nadu');
    await enterInField(tester, 'District', 'Madurai');
    await enterInField(tester, 'Pincode', '12');
    await tapText(tester, 'Continue');

    expect(find.text('Enter a valid 6-digit pincode'), findsOneWidget);
  });

  testWidgets('GSTIN is optional when user has none', (tester) async {
    await openRoute(tester, AppRoutes.gstDetails);
    await tapText(tester, 'Continue');

    expect(find.text('Step 5 of 5'), findsOneWidget);
  });

  testWidgets('GSTIN must be 15 characters when entered', (tester) async {
    await openRoute(tester, AppRoutes.gstDetails);
    await tapText(tester, 'I have GSTIN');

    await enterInField(tester, 'GSTIN', '123');
    await tapText(tester, 'Continue');
    expect(
      find.text('GSTIN must be 15 alphanumeric characters'),
      findsOneWidget,
    );

    await enterInField(tester, 'GSTIN', '29ABCDE1234F1Z5');
    await tapText(tester, 'Continue');
    expect(find.text('Step 5 of 5'), findsOneWidget);
  });
}
