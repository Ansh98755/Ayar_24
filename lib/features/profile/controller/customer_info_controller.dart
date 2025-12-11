import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:ayar_app/features/profile/repository/customer_info_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomerInfoState {
  const CustomerInfoState({
    this.info,
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.hasLoaded = false,
    this.saving = false,
  });

  final CustomerInfo? info;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool hasLoaded;
  final bool saving;

  CustomerInfoState copyWith({
    Object? info = _sentinel,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? hasLoaded,
    bool? saving,
  }) {
    return CustomerInfoState(
      info: identical(info, _sentinel) ? this.info : info as CustomerInfo?,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      saving: saving ?? this.saving,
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
    if ((state.loading && !force) || (state.hasLoaded && !force)) return;

    final sessionAsync = _ref.read(appSessionControllerProvider);
    final session = sessionAsync.valueOrNull;
    if (sessionAsync.isLoading && session == null) {
      state = state.copyWith(
        loading: true,
        requiresAuth: false,
        error: null,
      );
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

    state = state.copyWith(
      loading: true,
      error: null,
      requiresAuth: false,
    );
    try {
      final info = await _repo.getCustomerInfo();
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
    state = state.copyWith(saving: true, error: null);
    try {
      final updated = await _repo.updateCustomerInfo(request);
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

  void clear() {
    state = const CustomerInfoState(saving: false);
  }
}

final customerInfoControllerProvider =
    StateNotifierProvider<CustomerInfoController, CustomerInfoState>((ref) {
  return CustomerInfoController(ref);
});
