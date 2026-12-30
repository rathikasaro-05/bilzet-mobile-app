import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/features/auth/providers/auth_provider.dart';

/// Finds the TextFormField that belongs to a given label.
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
  await tester.enterText(fieldWithLabel(label), value);
  await tester.pump();
}

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: BilzetApp()));
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, String label) async {
  final finder = find.text(label);
  // Real users scroll to reach lower buttons; tests must do the same.
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> loginWith(WidgetTester tester, String identifier) async {
  await enterInField(tester, 'Email or Mobile Number', identifier);
  await enterInField(tester, 'Password', 'password123');
  await tapAndSettle(tester, 'Login');
}

void main() {
  testWidgets('Welcome screen shows headline and opens Login',
      (tester) async {
    await pumpApp(tester);

    expect(
      find.text('Run Your Business Smarter with BILZET'),
      findsOneWidget,
    );
    expect(
      find.text('Billing, Inventory, GST and more in one simple app.'),
      findsOneWidget,
    );

    await tapAndSettle(tester, 'Get Started');
    expect(find.text('Login to Your Account'), findsOneWidget);
  });

  testWidgets('Login shows required errors for empty fields', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, 'Get Started');
    await tapAndSettle(tester, 'Login');

    expect(find.text('Email or Mobile Number is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Login password visibility toggle works', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, 'Get Started');

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });

  testWidgets('Valid login navigates to OTP with the entered number',
      (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, 'Get Started');
    await loginWith(tester, '9876543210');

    expect(find.text('Verify Your Mobile Number'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(6));
  });

  testWidgets('OTP rejects wrong code and accepts mock code 123456',
      (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, 'Get Started');
    await loginWith(tester, '9876543210');

    // Wrong OTP
    final boxes = find.byType(TextFormField);
    for (int i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '0');
    }
    await tapAndSettle(tester, 'Verify OTP');

    expect(
      find.text('Invalid OTP. Use 123456 for this demo.'),
      findsOneWidget,
    );

    // Correct mock OTP
    for (int i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), kMockOtpCode[i]);
    }
    await tapAndSettle(tester, 'Verify OTP');

    expect(find.text('Business Information'), findsOneWidget);
  });

  testWidgets('Register validates inputs and terms before OTP',
      (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, 'Get Started');
    await tapAndSettle(tester, 'Register');

    expect(find.text('Create Your BILZET Account'), findsOneWidget);

    await tapAndSettle(tester, 'Register');
    expect(find.text('Full name is required'), findsOneWidget);

    await enterInField(tester, 'Full Name', 'Rathika Saravanan');
    await enterInField(tester, 'Mobile Number', '9876543210');
    await enterInField(tester, 'Email Address', 'rathika@example.com');
    await enterInField(tester, 'Create Password', 'password123');

    // Terms not accepted yet
    await tapAndSettle(tester, 'Register');
    expect(
      find.text('Please accept the Terms & Conditions'),
      findsOneWidget,
    );

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tapAndSettle(tester, 'Register');

    expect(find.text('Verify Your Mobile Number'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
  });
}
