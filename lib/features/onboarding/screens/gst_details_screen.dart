import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validators/input_validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress.dart';

/// Onboarding Step 4: optional GST details.
///
/// GSTIN is optional. When the user chooses "I have GSTIN" and enters a value,
/// [InputValidators.gstin] enforces exactly 15 alphanumeric characters.
class GstDetailsScreen extends ConsumerStatefulWidget {
  const GstDetailsScreen({super.key});

  @override
  ConsumerState<GstDetailsScreen> createState() => _GstDetailsScreenState();
}

class _GstDetailsScreenState extends ConsumerState<GstDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late bool _hasGstin;
  late final TextEditingController _gstinController;
  late final TextEditingController _legalNameController;
  late final TextEditingController _stateCodeController;

  @override
  void initState() {
    super.initState();
    final data = ref.read(onboardingProvider);
    _hasGstin = data.hasGstin;
    _gstinController = TextEditingController(text: data.gstin);
    _legalNameController = TextEditingController(text: data.legalBusinessName);
    _stateCodeController = TextEditingController(text: data.gstStateCode);
  }

  @override
  void dispose() {
    _gstinController.dispose();
    _legalNameController.dispose();
    _stateCodeController.dispose();
    super.dispose();
  }

  void _setHasGstin(bool value) {
    setState(() => _hasGstin = value);
  }

  void _continue() {
    if (_hasGstin && !_formKey.currentState!.validate()) return;

    ref.read(onboardingProvider.notifier).updateGstDetails(
          hasGstin: _hasGstin,
          gstin: _gstinController.text.trim().toUpperCase(),
          legalBusinessName: _legalNameController.text.trim(),
          gstStateCode: _stateCodeController.text.trim(),
        );

    context.push(AppRoutes.freeTrial);
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingProgress(
              step: 4,
              title: 'GST Details',
              onBack: () => context.pop(),
            ),
            const Text(
              'Do you have a GSTIN?',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _GstChoiceCard(
              label: "I have GSTIN",
              isSelected: _hasGstin,
              onTap: () => _setHasGstin(true),
            ),
            const SizedBox(height: 10),
            _GstChoiceCard(
              label: "I don't have GSTIN",
              isSelected: !_hasGstin,
              onTap: () => _setHasGstin(false),
            ),
            const SizedBox(height: 20),
            if (_hasGstin) ...[
              AppTextField(
                label: 'GSTIN',
                hint: '15-character GSTIN',
                controller: _gstinController,
                prefixIcon: Icons.receipt_long_outlined,
                textInputAction: TextInputAction.next,
                validator: InputValidators.gstin,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Legal Business Name',
                hint: 'Name as per GST registration',
                controller: _legalNameController,
                prefixIcon: Icons.business_outlined,
                textInputAction: TextInputAction.next,
                isOptional: true,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'GST State Code',
                hint: 'e.g. 29',
                controller: _stateCodeController,
                prefixIcon: Icons.numbers_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                isOptional: true,
                onFieldSubmitted: (_) => _continue(),
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.blue,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No GSTIN? You can continue and add it later.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            AppButton(label: 'Continue', onPressed: _continue),
          ],
        ),
      ),
    );
  }
}

class _GstChoiceCard extends StatelessWidget {
  const _GstChoiceCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.lightBackground : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.blue : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.blue : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
