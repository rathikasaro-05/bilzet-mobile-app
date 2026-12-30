import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/auth_provider.dart';

/// Six-box OTP verification screen using the mock code 123456.
///
/// No SMS is sent and no backend is called — this matches the assignment's
/// "six-digit mock OTP verification using 123456" requirement.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  Timer? _resendTimer;
  int _secondsRemaining = 30;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _secondsRemaining = 30;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsRemaining--);
      if (_secondsRemaining <= 0) timer.cancel();
    });
  }

  /// Keeps only digits, auto-advances to the next box, and distributes pasted
  /// codes across multiple boxes.
  void _onOtpChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      _controllers[index].clear();
      setState(() => _errorMessage = null);
      return;
    }

    if (digits.length > 1) {
      for (int i = index;
          i < _controllers.length && i - index < digits.length;
          i++) {
        _controllers[i].text = digits[i - index];
      }
      final next = (index + digits.length).clamp(0, _controllers.length - 1);
      _focusNodes[next].requestFocus();
    } else {
      _controllers[index].text = digits;
      if (index < _controllers.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    }
    setState(() => _errorMessage = null);
  }

  void _verifyOtp() {
    final code = _controllers.map((controller) => controller.text).join();
    if (code.length != 6) {
      setState(() => _errorMessage = 'Please enter all 6 digits');
      return;
    }
    if (code != kMockOtpCode) {
      setState(
        () => _errorMessage = 'Invalid OTP. Use 123456 for this demo.',
      );
      return;
    }

    ref.read(authProvider.notifier).clearVerification();
    // Remove Login/Register/OTP from the back stack after verification.
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.businessInfo,
      (route) => false,
    );
  }

  void _resendOtp() {
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes.first.requestFocus();
    _startResendTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mock OTP 123456 has been resent.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final identifier = ref.watch(authProvider).pendingVerification;

    return AppScreen(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.primary),
        title: const AppLogo(height: 24),
        centerTitle: false,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const Text(
            'Verify Your Mobile Number',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Enter the 6-digit code sent to',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            identifier.isEmpty ? 'your registered mobile number' : identifier,
            style: const TextStyle(
              color: AppColors.blue,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.blue,
                ),
                const SizedBox(width: 8),
                Text(
                  'Demo OTP: $kMockOtpCode',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              for (int i = 0; i < 6; i++) ...[
                Expanded(child: _otpBox(i)),
                if (i < 5) const SizedBox(width: 8),
              ],
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 28),
          AppButton(label: 'Verify OTP', onPressed: _verifyOtp),
          const SizedBox(height: 20),
          Center(
            child: _secondsRemaining > 0
                ? Text(
                    'Resend OTP in 0:${_secondsRemaining.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  )
                : TextButton(
                    onPressed: _resendOtp,
                    child: const Text('Resend OTP'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _otpBox(int index) {
    return SizedBox(
      height: 56,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        autofocus: index == 0,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        onChanged: (value) => _onOtpChanged(index, value),
        decoration: const InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          hintText: '0',
        ),
      ),
    );
  }
}
