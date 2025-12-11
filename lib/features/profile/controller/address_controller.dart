import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/profile/repository/address_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddressState {
  const AddressState({
    this.items = const [],
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.saving = false,
    this.hasLoaded = false,
  });

  final List<CustomerAddress> items;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool saving;
  final bool hasLoaded;

  AddressState copyWith({
    List<CustomerAddress>? items,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? saving,
    bool? hasLoaded,
  }) {
    return AddressState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      saving: saving ?? this.saving,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class AddressController extends StateNotifier<AddressState> {
  AddressController(this._ref) : super(const AddressState());

  final Ref _ref;

  AddressRepository get _repo => _ref.read(addressRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if ((state.loading && !force) || (state.hasLoaded && !force)) return;

    final session = _ref.read(appSessionControllerProvider).valueOrNull;
    if (session == null || !session.loggedIn) {
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        error: null,
        hasLoaded: true,
        items: const [],
      );
      return;
    }

    state = state.copyWith(
      loading: true,
      requiresAuth: false,
      error: null,
    );
    try {
      final addresses = await _repo.getAddresses();
      state = state.copyWith(
        items: addresses,
        loading: false,
        error: null,
        hasLoaded: true,
      );
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      debugPrint('[AddressController] load error: $e');
      state = state.copyWith(
        loading: false,
        requiresAuth: unauthorized,
        error: unauthorized ? null : e.toString(),
        hasLoaded: true,
      );
    }
  }

  Future<String?> addOrUpdate(AddressRequest request) async {
    if (state.saving) return null;
    state = state.copyWith(saving: true, error: null);
    try {
      CustomerAddress updated;
      if (request.id != null && request.id! > 0) {
        updated = await _repo.update(request);
        final newItems = state.items.map((addr) {
          if (addr.id == updated.id) return updated;
          return addr;
        }).toList();
        state = state.copyWith(items: newItems, saving: false);
      } else {
        updated = await _repo.add(request);
        final newItems = [...state.items, updated];
        state = state.copyWith(items: newItems, saving: false);
      }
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

  Future<String?> delete(int id) async {
    if (state.saving) return null;
    state = state.copyWith(saving: true, error: null);
    try {
      await _repo.delete(id);
      state = state.copyWith(
        saving: false,
        items: state.items.where((addr) => addr.id != id).toList(),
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
}

final addressControllerProvider =
    StateNotifierProvider<AddressController, AddressState>((ref) {
  return AddressController(ref);
});
