import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_screen.dart';
import '../../inventory/providers/products_provider.dart';
import '../../onboarding/providers/onboarding_provider.dart';
import '../../purchases/providers/purchases_provider.dart';
import '../../purchases/providers/suppliers_provider.dart';

/// Temporary destination after onboarding.
///
/// This screen proves the end-to-end navigation flow and displays the
/// business data saved in Riverpod. Replace it with the real Dashboard once
/// the company provides its dashboard design and API specifications.
class TemporaryDashboardScreen extends ConsumerWidget {
  const TemporaryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(onboardingProvider);
    final productCount = ref.watch(productsProvider).length;
    final supplierCount = ref.watch(suppliersProvider).length;
    final purchaseCount = ref.watch(purchasesProvider).length;
    final businessName = data.businessName.isEmpty
        ? 'your business'
        : data.businessName;

    void showMockNotice(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    return AppScreen(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(height: 22),
            SizedBox(width: 12),
            Text('Dashboard'),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppColors.primary),
            tooltip: 'Notifications',
            onPressed: () => showMockNotice(
              'Notifications will be available in the full Dashboard module.',
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to BILZET',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  businessName,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (data.businessType.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      data.businessType,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Your business onboarding is complete.',
                  style: TextStyle(
                    color: AppColors.lightBackground,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Overview',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              const _SummaryCard(
                icon: Icons.currency_rupee,
                title: "Today's Sales",
                value: '₹0.00',
              ),
              const _SummaryCard(
                icon: Icons.receipt_long_outlined,
                title: 'Invoices',
                value: '0',
              ),
              _SummaryCard(
                icon: Icons.inventory_2_outlined,
                title: 'Inventory Items',
                value: '$productCount',
                onTap: () => context.push(AppRoutes.products),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary, size: 18),
              ),
              _SummaryCard(
                icon: data.hasGstin
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                title: 'GST Status',
                value: data.hasGstin ? 'GSTIN Added' : 'Not Added',
                valueColor: data.hasGstin ? AppColors.success : null,
              ),
              _SummaryCard(
                icon: Icons.storefront_outlined,
                title: 'Suppliers',
                value: '$supplierCount',
                onTap: () => context.push(AppRoutes.suppliers),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary, size: 18),
              ),
              _SummaryCard(
                icon: Icons.shopping_cart_outlined,
                title: 'Purchases',
                value: '$purchaseCount',
                onTap: () => context.push(AppRoutes.purchases),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppColors.blue, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Temporary Dashboard: the full dashboard will be integrated '
                    'once the company provides its design and API specifications.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Create Invoice',
            icon: Icons.add_circle_outline,
            onPressed: () => showMockNotice(
              'Invoice creation will be available in the Dashboard module.',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppColors.blue, size: 22),
                  const Spacer(),
                  trailing ?? const SizedBox.shrink(),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      color: valueColor ?? AppColors.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
