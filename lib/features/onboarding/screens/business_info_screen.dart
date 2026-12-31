import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/validators/input_validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_progress.dart';

/// Onboarding Step 1: basic business and owner details.
class BusinessInfoScreen extends ConsumerStatefulWidget {
  const BusinessInfoScreen({super.key});

  @override
  ConsumerState<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends ConsumerState<BusinessInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _businessNameController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    // Prefill from Riverpod so going Back from Step 2 keeps the answers.
    final data = ref.read(onboardingProvider);
    _businessNameController = TextEditingController(text: data.businessName);
    _ownerNameController = TextEditingController(text: data.ownerName);
    _mobileController = TextEditingController(text: data.mobileNumber);
    _emailController = TextEditingController(text: data.email);
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(onboardingProvider.notifier).updateBusinessInfo(
          businessName: _businessNameController.text.trim(),
          ownerName: _ownerNameController.text.trim(),
          mobileNumber: _mobileController.text.trim(),
          email: _emailController.text.trim(),
        );

    context.push(AppRoutes.businessType);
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
              step: 1,
              title: 'Business Information',
              onBack: () => context.pop(),
            ),
            AppTextField(
              label: 'Business Name',
              hint: 'e.g. Rathika General Stores',
              controller: _businessNameController,
              prefixIcon: Icons.store_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  InputValidators.required(value, fieldName: 'Business name'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Owner Name',
              hint: 'Enter owner full name',
              controller: _ownerNameController,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  InputValidators.required(value, fieldName: 'Owner name'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Mobile Number',
              hint: '10-digit mobile number',
              controller: _mobileController,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: InputValidators.mobile,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              isOptional: true,
              validator: (value) => InputValidators.email(value, optional: true),
              onFieldSubmitted: (_) => _continue(),
            ),
            const SizedBox(height: 24),
            AppButton(label: 'Continue', onPressed: _continue),
          ],
        ),
      ),
    );
  }
}
