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

/// Login screen with email/mobile + password validation and mock OTP handoff.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Accept either an email address or a 10-digit Indian mobile number.
  String? _validateIdentifier(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email or Mobile Number is required';
    return text.contains('@')
        ? InputValidators.email(text)
        : InputValidators.mobile(text);
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;

    // Store the identifier in Riverpod so the OTP screen can display it.
    ref
        .read(authProvider.notifier)
        .beginLoginVerification(_identifierController.text.trim());

    Navigator.pushReplacementNamed(context, AppRoutes.otp);
  }

  void _showMockNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              'Login to Your Account',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Continue to manage your business.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            AppTextField(
              label: 'Email or Mobile Number',
              hint: 'Enter your email or mobile number',
              controller: _identifierController,
              prefixIcon: Icons.person_outline,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              validator: _validateIdentifier,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: InputValidators.password,
              onFieldSubmitted: (_) => _login(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _showMockNotice(
                  'Forgot Password will be connected after backend specifications.',
                ),
                child: const Text('Forgot Password?'),
              ),
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Login', onPressed: _login),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Continue with Google',
              variant: AppButtonVariant.outlined,
              onPressed: () => _showMockNotice(
                'Google sign-in is a mock option until company API specs arrive.',
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  "Don't have an account?",
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.register,
                  ),
                  child: const Text('Register'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
