import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_screen.dart';

/// First screen of the app: brand, business illustration and Get Started CTA.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScreen(
      backgroundColor: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Builder(
        builder: (context) {
          // MediaQuery gives the screen height even inside a scroll view
          // (a LayoutBuilder there would report infinite height).
          final screenHeight = MediaQuery.sizeOf(context).height;
          final illustrationSize =
              (screenHeight * 0.24).clamp(140.0, 220.0);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AppLogo(height: 40),
              ),
              SizedBox(height: (screenHeight * 0.05).clamp(24.0, 48.0)),
              _BusinessIllustration(size: illustrationSize),
              SizedBox(height: (screenHeight * 0.05).clamp(24.0, 48.0)),
              const Text(
                'Run Your Business Smarter with BILZET',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Billing, Inventory, GST and more in one simple app.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              SizedBox(height: (screenHeight * 0.05).clamp(24.0, 48.0)),
              AppButton(
                label: 'Get Started',
                onPressed: () => context.push(AppRoutes.login),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}

/// Vector-style shop illustration built from simple Flutter widgets.
///
/// Replace this with Image.asset('assets/images/shop_illustration.png')
/// when the official BILZET illustration is available.
class _BusinessIllustration extends StatelessWidget {
  const _BusinessIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: AppColors.lightBackground,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: size * 0.74,
            height: size * 0.74,
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),
          Icon(
            Icons.storefront_outlined,
            size: size * 0.42,
            color: AppColors.blue,
          ),
          Positioned(
            right: size * 0.12,
            bottom: size * 0.16,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.trending_up,
                size: size * 0.12,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
