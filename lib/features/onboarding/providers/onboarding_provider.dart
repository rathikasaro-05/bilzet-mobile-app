import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All values entered across the 5 business onboarding steps.
///
/// Because this is an immutable class (all fields are `final`), updating it
/// produces a new object with `copyWith`. Riverpod compares the old and new
/// state and rebuilds only the widgets that are watching it.
class OnboardingData {
  const OnboardingData({
    this.businessName = '',
    this.ownerName = '',
    this.mobileNumber = '',
    this.email = '',
    this.businessType = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.state = '',
    this.district = '',
    this.pincode = '',
    this.hasGstin = false,
    this.gstin = '',
    this.legalBusinessName = '',
    this.gstStateCode = '',
  });

  // Step 1 – Business Information
  final String businessName;
  final String ownerName;
  final String mobileNumber;
  final String email;

  // Step 2 – Business Type
  final String businessType;

  // Step 3 – Business Address
  final String addressLine1;
  final String addressLine2;
  final String state;
  final String district;
  final String pincode;

  // Step 4 – GST Details
  final bool hasGstin;
  final String gstin;
  final String legalBusinessName;
  final String gstStateCode;

  OnboardingData copyWith({
    String? businessName,
    String? ownerName,
    String? mobileNumber,
    String? email,
    String? businessType,
    String? addressLine1,
    String? addressLine2,
    String? state,
    String? district,
    String? pincode,
    bool? hasGstin,
    String? gstin,
    String? legalBusinessName,
    String? gstStateCode,
  }) {
    return OnboardingData(
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      businessType: businessType ?? this.businessType,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      state: state ?? this.state,
      district: district ?? this.district,
      pincode: pincode ?? this.pincode,
      hasGstin: hasGstin ?? this.hasGstin,
      gstin: gstin ?? this.gstin,
      legalBusinessName: legalBusinessName ?? this.legalBusinessName,
      gstStateCode: gstStateCode ?? this.gstStateCode,
    );
  }
}

/// Riverpod controller for onboarding state.
///
/// `Notifier` lives inside `ProviderScope` (see main.dart), so the same data
/// survives navigating forward/backward between all 5 onboarding steps.
class OnboardingController extends Notifier<OnboardingData> {
  @override
  OnboardingData build() => const OnboardingData();

  /// Replace the current data (used by each step's "Continue" button).
  void update(OnboardingData data) => state = data;

  /// Step 1 – Business Information.
  void updateBusinessInfo({
    required String businessName,
    required String ownerName,
    required String mobileNumber,
    required String email,
  }) {
    state = state.copyWith(
      businessName: businessName,
      ownerName: ownerName,
      mobileNumber: mobileNumber,
      email: email,
    );
  }

  /// Step 2 – Business Type.
  void selectBusinessType(String businessType) {
    state = state.copyWith(businessType: businessType);
  }

  /// Step 3 – Business Address.
  void updateAddress({
    required String addressLine1,
    required String addressLine2,
    required String stateName,
    required String district,
    required String pincode,
  }) {
    state = state.copyWith(
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      state: stateName,
      district: district,
      pincode: pincode,
    );
  }

  /// Step 4 – GST Details.
  void updateGstDetails({
    required bool hasGstin,
    required String gstin,
    required String legalBusinessName,
    required String gstStateCode,
  }) {
    state = state.copyWith(
      hasGstin: hasGstin,
      gstin: hasGstin ? gstin : '',
      legalBusinessName: hasGstin ? legalBusinessName : '',
      gstStateCode: hasGstin ? gstStateCode : '',
    );
  }

  /// Clear the data if the user starts onboarding again.
  void reset() => state = const OnboardingData();
}

/// The provider screens read with `ref.watch(onboardingProvider)` and
/// update with `ref.read(onboardingProvider.notifier).update(...)`.
final onboardingProvider =
    NotifierProvider<OnboardingController, OnboardingData>(
      OnboardingController.new,
    );
