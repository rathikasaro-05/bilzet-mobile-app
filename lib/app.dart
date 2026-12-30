import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/otp_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/dashboard/screens/temporary_dashboard_screen.dart';
import 'features/onboarding/screens/business_address_screen.dart';
import 'features/onboarding/screens/business_info_screen.dart';
import 'features/onboarding/screens/business_type_screen.dart';
import 'features/onboarding/screens/gst_details_screen.dart';
import 'features/onboarding/screens/start_free_trial_screen.dart';

/// Central list of route names.
///
/// Keeping them in one place avoids typos when navigating between screens.
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String businessInfo = '/onboarding/business-info';
  static const String businessType = '/onboarding/business-type';
  static const String businessAddress = '/onboarding/business-address';
  static const String gstDetails = '/onboarding/gst-details';
  static const String freeTrial = '/onboarding/free-trial';
  static const String dashboard = '/dashboard';
}

/// Root widget of the BILZET application.
class BilzetApp extends StatelessWidget {
  const BilzetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BILZET',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.welcome,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  /// Maps a route name to its screen.
  static Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? AppRoutes.welcome;

    final Widget screen = switch (routeName) {
      AppRoutes.welcome => const WelcomeScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.register => const RegisterScreen(),
      AppRoutes.otp => const OtpScreen(),
      AppRoutes.businessInfo => const BusinessInfoScreen(),
      AppRoutes.businessType => const BusinessTypeScreen(),
      AppRoutes.businessAddress => const BusinessAddressScreen(),
      AppRoutes.gstDetails => const GstDetailsScreen(),
      AppRoutes.freeTrial => const StartFreeTrialScreen(),
      AppRoutes.dashboard => const TemporaryDashboardScreen(),
      _ => const WelcomeScreen(),
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => screen,
    );
  }
}
