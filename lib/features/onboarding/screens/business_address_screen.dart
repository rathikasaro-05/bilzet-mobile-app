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

/// Onboarding Step 3: business address details.
class BusinessAddressScreen extends ConsumerStatefulWidget {
  const BusinessAddressScreen({super.key});

  @override
  ConsumerState<BusinessAddressScreen> createState() =>
      _BusinessAddressScreenState();
}

class _BusinessAddressScreenState extends ConsumerState<BusinessAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _line1Controller;
  late final TextEditingController _line2Controller;
  late final TextEditingController _stateController;
  late final TextEditingController _districtController;
  late final TextEditingController _pincodeController;

  @override
  void initState() {
    super.initState();
    final data = ref.read(onboardingProvider);
    _line1Controller = TextEditingController(text: data.addressLine1);
    _line2Controller = TextEditingController(text: data.addressLine2);
    _stateController = TextEditingController(text: data.state);
    _districtController = TextEditingController(text: data.district);
    _pincodeController = TextEditingController(text: data.pincode);
  }

  @override
  void dispose() {
    _line1Controller.dispose();
    _line2Controller.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(onboardingProvider.notifier).updateAddress(
          addressLine1: _line1Controller.text.trim(),
          addressLine2: _line2Controller.text.trim(),
          stateName: _stateController.text.trim(),
          district: _districtController.text.trim(),
          pincode: _pincodeController.text.trim(),
        );

    context.push(AppRoutes.gstDetails);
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
              step: 3,
              title: 'Business Address',
              onBack: () => context.pop(),
            ),
            AppTextField(
              label: 'Address Line 1',
              hint: 'Shop / building name and street',
              controller: _line1Controller,
              prefixIcon: Icons.location_on_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  InputValidators.required(value, fieldName: 'Address line 1'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Address Line 2',
              hint: 'Landmark, area (optional)',
              controller: _line2Controller,
              prefixIcon: Icons.location_city_outlined,
              textInputAction: TextInputAction.next,
              isOptional: true,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'State',
              hint: 'e.g. Tamil Nadu',
              controller: _stateController,
              prefixIcon: Icons.map_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  InputValidators.required(value, fieldName: 'State'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'District',
              hint: 'e.g. Madurai',
              controller: _districtController,
              prefixIcon: Icons.account_tree_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  InputValidators.required(value, fieldName: 'District'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Pincode',
              hint: '6-digit pincode',
              controller: _pincodeController,
              prefixIcon: Icons.markunread_mailbox_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              validator: InputValidators.pincode,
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
