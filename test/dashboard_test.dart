import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';

Future<void> enterInField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final finder = find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );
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

void main() {
  testWidgets('Full app flow from Welcome to Dashboard keeps business data',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BilzetApp()));
    await tester.pumpAndSettle();

    // Welcome -> Login
    await tapText(tester, 'Get Started');

    // Login -> OTP
    await enterInField(tester, 'Email or Mobile Number', '9876543210');
    await enterInField(tester, 'Password', 'password123');
    await tapText(tester, 'Login');

    // OTP 123456 -> Step 1
    final otpBoxes = find.byType(TextFormField);
    for (int i = 0; i < 6; i++) {
      await tester.enterText(otpBoxes.at(i), '123456'[i]);
    }
    await tapText(tester, 'Verify OTP');

    // Step 1: Business Information
    await enterInField(tester, 'Business Name', 'Rathika General Stores');
    await enterInField(tester, 'Owner Name', 'Rathika Saravanan');
    await enterInField(tester, 'Mobile Number', '9876543210');
    await tapText(tester, 'Continue');

    // Step 2: Business Type
    await tapText(tester, 'Retail Shop');
    await tapText(tester, 'Continue');

    // Step 3: Business Address
    await enterInField(tester, 'Address Line 1', '12 Main Street');
    await enterInField(tester, 'State', 'Tamil Nadu');
    await enterInField(tester, 'District', 'Madurai');
    await enterInField(tester, 'Pincode', '625001');
    await tapText(tester, 'Continue');

    // Step 4: GST Details
    await tapText(tester, 'I have GSTIN');
    await enterInField(tester, 'GSTIN', '29ABCDE1234F1Z5');
    await tapText(tester, 'Continue');

    // Step 5: Free Trial -> Dashboard
    expect(find.text('Start Your Free Trial'), findsOneWidget);
    await tapText(tester, 'Start 14-Day Free Trial');

    // Temporary Dashboard displays data saved across all 5 steps.
    expect(find.text('Welcome to BILZET'), findsOneWidget);
    expect(find.text('Rathika General Stores'), findsOneWidget);
    expect(find.text('Retail Shop'), findsOneWidget);
    expect(find.text('GSTIN Added'), findsOneWidget);
    expect(find.textContaining('Temporary Dashboard'), findsOneWidget);
  });
}
