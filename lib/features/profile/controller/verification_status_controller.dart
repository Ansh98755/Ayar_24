import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/features/kyc/data/repository/kyc_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VerificationStatusState {
  const VerificationStatusState({
    this.status,
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.hasLoaded = false,
  });

  final KycStatusData? status;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool hasLoaded;

  VerificationStatusState copyWith({
    Object? status = _sentinel,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? hasLoaded,
  }) {
    return VerificationStatusState(
      status:
          identical(status, _sentinel) ? this.status : status as KycStatusData?,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class VerificationStatusController
    extends StateNotifier<VerificationStatusState> {
  VerificationStatusController(this._ref)
    : super(const VerificationStatusState());

  final Ref _ref;

  Future<void> load({bool force = false}) async {
    if ((state.loading && !force) || (state.hasLoaded && !force)) {
      if (kDebugMode) {
        debugPrint(
          '[VerificationStatusController] load skipped - loading=${state.loading} hasLoaded=${state.hasLoaded} force=$force',
        );
      }
      return;
    }

    final sessionAsync = _ref.read(appSessionControllerProvider);
    final session = sessionAsync.valueOrNull;
    if (sessionAsync.isLoading && session == null) {
      state = state.copyWith(loading: true, requiresAuth: false, error: null);
      return;
    }
    final loggedIn = session?.loggedIn ?? false;

    if (!loggedIn) {
      if (kDebugMode) {
        debugPrint(
          '[VerificationStatusController] User not logged in - setting requiresAuth',
        );
      }
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        status: null,
        error: null,
        hasLoaded: true,
      );
      return;
    }

    if (kDebugMode) {
      debugPrint(
        '[VerificationStatusController] Loading KYC status via GetKYCStatus API (force=$force)',
      );
    }
    state = state.copyWith(loading: true, error: null, requiresAuth: false);

    try {
      final repo = _ref.read(kycRepositoryProvider);
      // Call GetKYCStatus API without token (dio handles auth automatically)
      final response = await repo.getKycStatus();

      if (response.success && response.data != null) {
        final kycData = response.data!;
        if (kDebugMode) {
          debugPrint(
            '[VerificationStatusController] KYC Status loaded successfully:',
          );
          debugPrint(
            '[VerificationStatusController]   Tier 1 Verified: ${kycData.tier1Verified}',
          );
          debugPrint(
            '[VerificationStatusController]   Tier 2 Verified: ${kycData.tier2Verified}',
          );
          debugPrint(
            '[VerificationStatusController]   Tier 3 Requested: ${kycData.tier3Requested}',
          );
          debugPrint(
            '[VerificationStatusController]   Tier 3 Approved: ${kycData.tier3Approved}',
          );
        }
        state = state.copyWith(
          status: kycData,
          loading: false,
          error: null,
          requiresAuth: false,
          hasLoaded: true,
        );
      } else {
        if (kDebugMode) {
          debugPrint(
            '[VerificationStatusController] GetKYCStatus API returned unsuccessful response',
          );
        }
        state = state.copyWith(
          loading: false,
          error: 'Failed to load verification status',
          requiresAuth: false,
          hasLoaded: true,
        );
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[VerificationStatusController] Error loading KYC status: $error',
        );
      }
      state = state.copyWith(
        loading: false,
        error: error.toString(),
        requiresAuth: false,
        hasLoaded: true,
      );
    }
  }

  void clear() {
    state = const VerificationStatusState();
  }
}

final verificationStatusControllerProvider = StateNotifierProvider<
  VerificationStatusController,
  VerificationStatusState
>((ref) {
  return VerificationStatusController(ref);
});
