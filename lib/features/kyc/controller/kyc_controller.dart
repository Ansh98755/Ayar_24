import 'dart:async';

import 'package:ayar_app/utils/validators.dart' as validators;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kyc_controller.g.dart';

class KycState {
  const KycState({this.email = '', this.sending = false, this.lastOtpSentAt});

  final String email;
  final bool sending;
  final DateTime? lastOtpSentAt;

  bool get isValidEmail => validators.isValidEmail(email);

  KycState copyWith({
    String? email,
    bool? sending,
    Object? lastOtpSentAt = _sentinel,
  }) {
    return KycState(
      email: email ?? this.email,
      sending: sending ?? this.sending,
      lastOtpSentAt:
          identical(lastOtpSentAt, _sentinel)
              ? this.lastOtpSentAt
              : lastOtpSentAt as DateTime?,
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

  void reset() {
    state = const KycState();
  }
}
