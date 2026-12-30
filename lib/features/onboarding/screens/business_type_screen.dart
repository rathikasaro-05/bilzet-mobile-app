import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress.dart';

class _BusinessTypeOption {
  const _BusinessTypeOption({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

const List<_BusinessTypeOption> _businessTypes = [
  _BusinessTypeOption(label: 'Retail Shop', icon: Icons.storefront_outlined),
  _BusinessTypeOption(
      label: 'Supermarket', icon: Icons.local_grocery_store_outlined),
  _BusinessTypeOption(label: 'Wholesale', icon: Icons.inventory_2_outlined),
  _BusinessTypeOption(label: 'Distributor', icon: Icons.local_shipping_outlined),
  _BusinessTypeOption(label: 'Restaurant / Café', icon: Icons.restaurant_outlined),
  _BusinessTypeOption(label: 'Other Business', icon: Icons.business_outlined),
];

/// Onboarding Step 2: choose a business type using selectable icon cards.
class BusinessTypeScreen extends ConsumerWidget {
  const BusinessTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(onboardingProvider).businessType;

    return AppScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingProgress(
            step: 2,
            title: 'Select Business Type',
            onBack: () => Navigator.pop(context),
          ),
          const Text(
            'Choose the option that best describes your business.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              for (final option in _businessTypes)
                _TypeCard(
                  option: option,
                  isSelected: selectedType == option.label,
                  onTap: () => ref
                      .read(onboardingProvider.notifier)
                      .selectBusinessType(option.label),
                ),
            ],
          ),
          if (selectedType.isEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Please select a business type to continue.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: 'Continue',
            onPressed: selectedType.isEmpty
                ? null
                : () => Navigator.pushNamed(
                      context,
                      AppRoutes.businessAddress,
                    ),
          ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _BusinessTypeOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.lightBackground : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.blue : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.blue.withValues(alpha: 0.12)
                        : AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    option.icon,
                    color: isSelected ? AppColors.blue : AppColors.primary,
                    size: 24,
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 20,
                  ),
              ],
            ),
            Text(
              option.label,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
