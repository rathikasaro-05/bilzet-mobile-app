import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress.dart';

const List<String> _trialBenefits = [
  'Try all premium features',
  'Create invoices and manage inventory',
  'No credit card required',
  'Upgrade anytime',
];

/// Onboarding Step 5: trial offer and final navigation to the Dashboard.
class StartFreeTrialScreen extends ConsumerWidget {
  const StartFreeTrialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessName = ref.watch(onboardingProvider).businessName;

    void goToDashboard() {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.dashboard,
        (route) => false,
      );
    }

    return AppScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingProgress(
            step: 5,
            title: 'Start Your Free Trial',
            onBack: () => Navigator.pop(context),
          ),
          if (businessName.isNotEmpty) ...[
            Text(
              "You're all set, $businessName!",
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    '14 DAYS FREE',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Explore BILZET with no commitment',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                for (final benefit in _trialBenefits) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            benefit,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          AppButton(
            label: 'Start 14-Day Free Trial',
            onPressed: goToDashboard,
          ),
          const SizedBox(height: 8),
          AppButton(
            label: "I'll do this later",
            variant: AppButtonVariant.text,
            onPressed: goToDashboard,
          ),
        ],
      ),
    );
  }
}
