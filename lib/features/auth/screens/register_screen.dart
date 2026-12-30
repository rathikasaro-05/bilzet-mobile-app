import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validators/input_validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/auth_provider.dart';

/// Registration screen with field validation and Terms & Conditions consent.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _acceptedTerms = false;
  String? _termsError;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    final formValid = _formKey.currentState!.validate();
    final termsValid = _acceptedTerms;
    setState(() {
      _termsError = termsValid ? null : 'Please accept the Terms & Conditions';
    });

    if (!formValid || !termsValid) return;

    ref.read(authProvider.notifier).beginRegistrationVerification(
          fullName: _nameController.text.trim(),
          mobileNumber: _mobileController.text.trim(),
          email: _emailController.text.trim(),
        );

    Navigator.pushReplacementNamed(context, AppRoutes.otp);
  }

  void _showMockNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const linkStyle = TextStyle(
      color: AppColors.blue,
      fontWeight: FontWeight.w600,
      fontSize: 13,
    );

    return AppScreen(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.primary),
        title: const AppLogo(height: 24),
        centerTitle: false,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Create Your BILZET Account',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start managing bills, stock and GST in one place.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 28),
            AppTextField(
              label: 'Full Name',
              hint: 'Enter your full name',
              controller: _nameController,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  InputValidators.required(value, fieldName: 'Full name'),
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
              label: 'Email Address',
              hint: 'you@example.com',
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: InputValidators.email,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Create Password',
              hint: 'At least 8 characters',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: InputValidators.password,
              onFieldSubmitted: (_) => _register(),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: Checkbox(
                    value: _acceptedTerms,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (value) {
                      setState(() {
                        _acceptedTerms = value ?? false;
                        if (_acceptedTerms) _termsError = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'I agree to the ',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                        ),
                        InkWell(
                          onTap: () => _showMockNotice(
                            'Terms & Conditions will be shown once provided by the company.',
                          ),
                          child: const Text(
                            'Terms & Conditions',
                            style: linkStyle,
                          ),
                        ),
                        const Text(
                          ' and ',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                        ),
                        InkWell(
                          onTap: () => _showMockNotice(
                            'Privacy Policy will be shown once provided by the company.',
                          ),
                          child: const Text('Privacy Policy', style: linkStyle),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_termsError != null)
              Padding(
                padding: const EdgeInsets.only(left: 34, top: 4),
                child: Text(
                  _termsError!,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            AppButton(label: 'Register', onPressed: _register),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Already have an account?',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.login,
                  ),
                  child: const Text('Login'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
