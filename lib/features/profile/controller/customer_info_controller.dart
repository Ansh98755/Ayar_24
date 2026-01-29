import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:ayar_app/features/profile/repository/customer_info_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomerInfoState {
  const CustomerInfoState({
    this.info,
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.hasLoaded = false,
    this.saving = false,
    this.uploadingProfilePicture = false,
    this.pendingProfilePicturePath,
    this.profilePictureError,
  });

  final CustomerInfo? info;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool hasLoaded;
  final bool saving;
  final bool uploadingProfilePicture;

  /// Local file path of the picked image shown while uploading.
  final String? pendingProfilePicturePath;

  /// Error message when profile picture update failed.
  final String? profilePictureError;

  CustomerInfoState copyWith({
    Object? info = _sentinel,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? hasLoaded,
    bool? saving,
    bool? uploadingProfilePicture,
    Object? pendingProfilePicturePath = _sentinel,
    Object? profilePictureError = _sentinel,
  }) {
    return CustomerInfoState(
      info: identical(info, _sentinel) ? this.info : info as CustomerInfo?,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      saving: saving ?? this.saving,
      uploadingProfilePicture:
          uploadingProfilePicture ?? this.uploadingProfilePicture,
      pendingProfilePicturePath:
          identical(pendingProfilePicturePath, _sentinel)
              ? this.pendingProfilePicturePath
              : pendingProfilePicturePath as String?,
      profilePictureError:
          identical(profilePictureError, _sentinel)
              ? this.profilePictureError
              : profilePictureError as String?,
    );
  }

  static const _sentinel = Object();
}

class CustomerInfoController extends StateNotifier<CustomerInfoState> {
  CustomerInfoController(this._ref)
    : super(const CustomerInfoState(saving: false));

  final Ref _ref;

  CustomerInfoRepository get _repo => _ref.read(customerInfoRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if ((state.loading && !force) || (state.hasLoaded && !force)) {
      if (kDebugMode) {
        debugPrint(
          '[CustomerInfoController] load skipped loading=$state.loading hasLoaded=$state.hasLoaded force=$force',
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

    final hasToken = session?.authToken?.isNotEmpty ?? false;
    if (session == null || !session.loggedIn || !hasToken) {
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        error: null,
        info: null,
        hasLoaded: true,
      );
      return;
    }

    if (kDebugMode)
      debugPrint('[CustomerInfoController] load proceeding force=$force');
    state = state.copyWith(loading: true, error: null, requiresAuth: false);
    try {
      if (kDebugMode) {
        debugPrint(
          '[CustomerInfoController] Calling getCustomerInfo API for KYC verification check',
        );
      }
      final info = await _repo.getCustomerInfo();
      if (kDebugMode) {
        debugPrint(
          '[CustomerInfoController] KYC Verification API call completed:',
        );
        debugPrint('[CustomerInfoController]   Full Name: ${info.fullName}');
        debugPrint(
          '[CustomerInfoController]   Tier 1 Verified: ${info.tier1Verified}',
        );
        debugPrint(
          '[CustomerInfoController]   Tier 2 Verified: ${info.tier2Verified}',
        );
        debugPrint(
          '[CustomerInfoController]   Verification Status: ${info.verificationLabel}',
        );
      }
      state = state.copyWith(
        info: info,
        loading: false,
        error: null,
        requiresAuth: false,
        hasLoaded: true,
      );
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      if (unauthorized) {
        state = state.copyWith(
          loading: false,
          info: null,
          error: null,
          requiresAuth: true,
          hasLoaded: true,
        );
      } else {
        state = state.copyWith(
          loading: false,
          error: e.toString(),
          requiresAuth: false,
          hasLoaded: true,
        );
      }
    }
  }

  Future<String?> update(CustomerInfoUpdateRequest request) async {
    if (state.saving) return null;
    if (kDebugMode)
      debugPrint(
        '[CustomerInfoController] update request fullName=${request.fullName}',
      );
    state = state.copyWith(saving: true, error: null);
    try {
      final updated = await _repo.updateCustomerInfo(request);
      if (kDebugMode) {
        debugPrint(
          '[CustomerInfoController] update done state.info.fullName=${updated.fullName}',
        );
      }
      state = state.copyWith(
        info: updated,
        saving: false,
        error: null,
        requiresAuth: false,
        hasLoaded: true,
      );
      return null;
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      state = state.copyWith(
        saving: false,
        requiresAuth: unauthorized,
        error: unauthorized ? null : e.toString(),
      );
      return e.toString();
    }
  }

  Future<String?> updateProfilePicture(String filePath) async {
    if (state.uploadingProfilePicture) return null;
    if (kDebugMode)
      debugPrint(
        '[CustomerInfoController] updateProfilePicture start filePath=$filePath',
      );
    state = state.copyWith(
      uploadingProfilePicture: true,
      pendingProfilePicturePath: filePath,
      profilePictureError: null,
      error: null,
    );
    try {
      await _repo.updateProfilePicture(filePath);
      if (kDebugMode)
        debugPrint(
          '[CustomerInfoController] updateProfilePicture repo done, calling load(force: true)',
        );
      await load(force: true);
      if (kDebugMode) {
        debugPrint(
          '[CustomerInfoController] updateProfilePicture load done state.info.pictureUrl=${state.info?.pictureUrl}',
        );
      }
      state = state.copyWith(
        uploadingProfilePicture: false,
        pendingProfilePicturePath: null,
        profilePictureError: null,
      );
      return null;
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      state = state.copyWith(
        uploadingProfilePicture: false,
        pendingProfilePicturePath: null,
        profilePictureError: e.toString(),
        requiresAuth: unauthorized,
        error: unauthorized ? null : state.error,
      );
      return e.toString();
    }
  }

  void clearProfilePictureError() {
    state = state.copyWith(profilePictureError: null);
  }

  void clear() {
    state = const CustomerInfoState(saving: false);
  }
}

final customerInfoControllerProvider =
    StateNotifierProvider<CustomerInfoController, CustomerInfoState>((ref) {
      return CustomerInfoController(ref);
    });
