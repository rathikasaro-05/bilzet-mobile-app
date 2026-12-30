import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Temporary, in-memory state for the mock authentication flow.
///
/// IMPORTANT: This is NOT real authentication. No passwords are stored here
/// and no API is called. It only remembers which mobile number/identifier is
/// being verified so the OTP screen can display it.
class AuthState {
  const AuthState({
    this.fullName = '',
    this.mobileNumber = '',
    this.email = '',
    this.pendingVerification = '',
  });

  final String fullName;
  final String mobileNumber;
  final String email;
  final String pendingVerification;

  AuthState copyWith({
    String? fullName,
    String? mobileNumber,
    String? email,
    String? pendingVerification,
  }) {
    return AuthState(
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      pendingVerification: pendingVerification ?? this.pendingVerification,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  /// Called after a valid Login attempt.
  void beginLoginVerification(String identifier) {
    state = state.copyWith(pendingVerification: identifier);
  }

  /// Called after a valid Registration attempt.
  void beginRegistrationVerification({
    required String fullName,
    required String mobileNumber,
    required String email,
  }) {
    state = state.copyWith(
      fullName: fullName,
      mobileNumber: mobileNumber,
      email: email,
      pendingVerification: mobileNumber,
    );
  }

  /// Called once the mock OTP (123456) is verified.
  void clearVerification() {
    state = state.copyWith(pendingVerification: '');
  }
}

/// Screens read this with `ref.watch(authProvider)` or call
/// `ref.read(authProvider.notifier).beginLoginVerification(...)`.
final authProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The only OTP accepted in this demo, as required by the assignment.
const String kMockOtpCode = '123456';
