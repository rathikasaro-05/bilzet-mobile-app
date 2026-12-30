import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilzet_mobile_app/app.dart';
import 'package:bilzet_mobile_app/core/theme/app_colors.dart';
import 'package:bilzet_mobile_app/core/widgets/app_logo.dart';

void main() {
  testWidgets('BILZET app renders the theme and welcome screen',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BilzetApp()));
    await tester.pumpAndSettle();

    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.bySemanticsLabel('BILZET'), findsWidgets);
    expect(
      find.text('Run Your Business Smarter with BILZET'),
      findsOneWidget,
    );

    // Read the theme from a widget inside MaterialApp (not MaterialApp itself).
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.colorScheme.primary, AppColors.blue);
    expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
  });

  testWidgets('Get Started opens the Login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BilzetApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Login to Your Account'), findsOneWidget);
  });
}
