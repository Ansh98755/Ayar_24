import 'dart:async';

import 'package:ayar_app/utils/validators.dart' as validators;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kyc_controller.g.dart';

enum KycStage {
  emailVerification,
  tier1Verified,
  uploadCivilId,
  verifyMobileId,
  tier2Verified,
}

class KycState {
  const KycState({
    this.email = '',
    this.sending = false,
    this.lastOtpSentAt,
    this.stage = KycStage.emailVerification,
    this.civilIdFileName,
    this.civilIdNumber = '',
    this.mobileIdNumber = '',
    this.requestingMobileVerification = false,
  });

  final String email;
  final bool sending;
  final DateTime? lastOtpSentAt;
  final KycStage stage;
  final String? civilIdFileName;
  final String civilIdNumber;
  final String mobileIdNumber;
  final bool requestingMobileVerification;

  bool get isValidEmail => validators.isValidEmail(email);
  bool get canSendEmailOtp => isValidEmail && !sending;
  bool get isEmailVerified => stage.index >= KycStage.tier1Verified.index;

  bool get hasCivilId => civilIdFileName != null && civilIdFileName!.isNotEmpty;

  bool get canProceedFromCivilId => hasCivilId;

  bool get hasCivilIdNumber => civilIdNumber.trim().isNotEmpty;
  bool get hasMobileIdNumber => mobileIdNumber.trim().isNotEmpty;

  KycState copyWith({
    String? email,
    bool? sending,
    Object? lastOtpSentAt = _sentinel,
    KycStage? stage,
    Object? civilIdFileName = _sentinel,
    String? civilIdNumber,
    String? mobileIdNumber,
    bool? requestingMobileVerification,
  }) {
    return KycState(
      email: email ?? this.email,
      sending: sending ?? this.sending,
      lastOtpSentAt:
          identical(lastOtpSentAt, _sentinel)
              ? this.lastOtpSentAt
              : lastOtpSentAt as DateTime?,
      stage: stage ?? this.stage,
      civilIdFileName:
          identical(civilIdFileName, _sentinel)
              ? this.civilIdFileName
              : civilIdFileName as String?,
      civilIdNumber: civilIdNumber ?? this.civilIdNumber,
      mobileIdNumber: mobileIdNumber ?? this.mobileIdNumber,
      requestingMobileVerification:
          requestingMobileVerification ?? this.requestingMobileVerification,
    );
  }

  static const _sentinel = Object();
}

@riverpod
class KycController extends _$KycController {
  @override
  KycState build() => const KycState();

  void updateEmail(String email) {
    state = state.copyWith(email: email);
  }

  Future<bool> sendOtp() async {
    if (!state.isValidEmail || state.sending) return false;
    state = state.copyWith(sending: true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(sending: false, lastOtpSentAt: DateTime.now());
    return true;
  }

  void verifyEmail() {
    if (!state.isValidEmail) return;
    state = state.copyWith(stage: KycStage.tier1Verified);
  }

  void proceedToTier2() {
    if (!state.isEmailVerified) return;
    state = state.copyWith(stage: KycStage.uploadCivilId);
  }

  void setCivilIdFileName(String fileName) {
    state = state.copyWith(civilIdFileName: fileName);
  }

  void updateCivilIdNumber(String value) {
    state = state.copyWith(civilIdNumber: value);
  }

  void updateMobileIdNumber(String value) {
    state = state.copyWith(mobileIdNumber: value);
  }

  void proceedFromCivilId() {
    if (!state.canProceedFromCivilId) return;
    state = state.copyWith(stage: KycStage.verifyMobileId);
  }

  Future<void> requestMobileVerification() async {
    if (!state.hasCivilIdNumber) return;
    if (state.requestingMobileVerification) return;
    state = state.copyWith(requestingMobileVerification: true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    state = state.copyWith(
      requestingMobileVerification: false,
      stage: KycStage.tier2Verified,
      mobileIdNumber: state.civilIdNumber,
    );
  }

  void reset() {
    state = const KycState();
  }
}
