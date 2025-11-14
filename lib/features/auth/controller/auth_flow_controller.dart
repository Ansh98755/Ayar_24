import 'dart:async';

import 'package:ayar_app/utils/validators.dart' as validators;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_flow_controller.g.dart';

class AuthFlowState {
  const AuthFlowState({
    this.phoneNumber = '',
    this.otpCode = '',
    this.inlineBoxes = true,
    this.secondsLeft = 0,
    this.errorMessage,
  });

  final String phoneNumber;
  final String otpCode;
  final bool inlineBoxes;
  final int secondsLeft;
  final String? errorMessage;

  bool get isPhoneValid => validators.isValidKuwaitPhone(phoneNumber);
  bool get isOtpComplete =>
      inlineBoxes ? otpCode.length == 6 : otpCode.length >= 4;
  bool get canResend => secondsLeft == 0;

  AuthFlowState copyWith({
    String? phoneNumber,
    String? otpCode,
    bool? inlineBoxes,
    int? secondsLeft,
    Object? errorMessage = _sentinel,
  }) {
    return AuthFlowState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otpCode: otpCode ?? this.otpCode,
      inlineBoxes: inlineBoxes ?? this.inlineBoxes,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      errorMessage:
          identical(errorMessage, _sentinel)
              ? this.errorMessage
              : errorMessage as String?,
    );
  }

  static const _sentinel = Object();
}

@Riverpod(keepAlive: true)
class AuthFlowController extends _$AuthFlowController {
  Timer? _timer;

  @override
  AuthFlowState build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
    return const AuthFlowState();
  }

  void updatePhone(String phone) {
    state = state.copyWith(phoneNumber: phone, errorMessage: null);
  }

  bool validatePhone() {
    if (!state.isPhoneValid) {
      state = state.copyWith(errorMessage: 'Enter 8 digit Kuwait number');
      return false;
    }
    state = state.copyWith(errorMessage: null);
    return true;
  }

  void initializeOtpFlow({
    required String phoneNumber,
    required bool inlineBoxes,
  }) {
    state = state.copyWith(
      phoneNumber: phoneNumber,
      inlineBoxes: inlineBoxes,
      otpCode: '',
      errorMessage: null,
    );
    startTimer();
  }

  void startTimer({int from = 30}) {
    _timer?.cancel();
    state = state.copyWith(secondsLeft: from);
    if (from == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.secondsLeft - 1;
      if (next <= 0) {
        state = state.copyWith(secondsLeft: 0);
        timer.cancel();
      } else {
        state = state.copyWith(secondsLeft: next);
      }
    });
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void setOtp(String code) {
    state = state.copyWith(otpCode: code);
  }

  void clearOtp() {
    state = state.copyWith(otpCode: '');
  }

  void markInlineBoxes(bool inline) {
    if (state.inlineBoxes == inline) return;
    state = state.copyWith(inlineBoxes: inline);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  void reset() {
    stopTimer();
    state = const AuthFlowState();
  }
}
