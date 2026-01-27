import 'dart:convert';
import 'dart:io';

import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/profile/repository/address_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// #region agent log
void _log(String location, String message, Map<String, dynamic> data, {String? hypothesisId}) {
  try {
    final logFile = File('/Users/naveenchoudhary/Documents/AyarApp/ayar_app/.cursor/debug.log');
    final entry = jsonEncode({
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'location': location,
      'message': message,
      'data': data,
      'sessionId': 'debug-session',
      'runId': 'run1',
      if (hypothesisId != null) 'hypothesisId': hypothesisId,
    });
    logFile.writeAsStringSync('$entry\n', mode: FileMode.append);
  } catch (_) {}
}
// #endregion

class AddressState {
  const AddressState({
    this.items = const [],
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.saving = false,
    this.deleting = false,
    this.hasLoaded = false,
  });

  final List<CustomerAddress> items;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool saving;
  final bool deleting;
  final bool hasLoaded;

  AddressState copyWith({
    List<CustomerAddress>? items,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? saving,
    bool? deleting,
    bool? hasLoaded,
  }) {
    return AddressState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      saving: saving ?? this.saving,
      deleting: deleting ?? this.deleting,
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
      debugPrint('[AddressController] Loaded ${addresses.length} addresses');
      for (var i = 0; i < addresses.length; i++) {
        debugPrint('[AddressController] Address $i: id=${addresses[i].id}, name=${addresses[i].displayName}');
      }
      state = state.copyWith(
        items: addresses,
        loading: false,
        error: null,
        hasLoaded: true,
      );
      debugPrint('[AddressController] State updated: items=${state.items.length}, loading=${state.loading}, hasLoaded=${state.hasLoaded}');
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
    // #region agent log
    _log('address_controller.dart:addOrUpdate', 'addOrUpdate called', {
      'requestId': request.id,
      'isEdit': request.id != null && request.id! > 0,
      'requestJson': request.toJson(),
      'currentSaving': state.saving,
    }, hypothesisId: 'E');
    // #endregion
    
    if (state.saving) {
      // #region agent log
      _log('address_controller.dart:addOrUpdate', 'Already saving, returning null', {}, hypothesisId: 'E');
      // #endregion
      return null;
    }
    
    state = state.copyWith(saving: true, error: null);
    
    try {
      CustomerAddress updated;
      if (request.id != null && request.id! > 0) {
        // #region agent log
        _log('address_controller.dart:addOrUpdate', 'Updating existing address', {
          'addressId': request.id,
        }, hypothesisId: 'E');
        // #endregion
        
        updated = await _repo.update(request);
        
        // #region agent log
        _log('address_controller.dart:addOrUpdate', 'Update successful', {
          'updatedAddressId': updated.id,
        }, hypothesisId: 'E');
        // #endregion
        
        final newItems = state.items.map((addr) {
          if (addr.id == updated.id) return updated;
          return addr;
        }).toList();
        state = state.copyWith(items: newItems, saving: false);
      } else {
        // #region agent log
        _log('address_controller.dart:addOrUpdate', 'Adding new address', {}, hypothesisId: 'E');
        // #endregion
        
        updated = await _repo.add(request);
        
        // #region agent log
        _log('address_controller.dart:addOrUpdate', 'Add successful', {
          'newAddressId': updated.id,
          'addressCountBefore': state.items.length,
        }, hypothesisId: 'E,F');
        // #endregion
        
        final newItems = [...state.items, updated];
        state = state.copyWith(items: newItems, saving: false);
        
        // #region agent log
        _log('address_controller.dart:addOrUpdate', 'State updated with new address', {
          'addressCountAfter': newItems.length,
        }, hypothesisId: 'F');
        // #endregion
      }
      
      // #region agent log
      _log('address_controller.dart:addOrUpdate', 'addOrUpdate completed successfully', {}, hypothesisId: 'E');
      // #endregion
      
      return null;
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      
      // #region agent log
      _log('address_controller.dart:addOrUpdate', 'Error in addOrUpdate', {
        'error': e.toString(),
        'errorType': e.runtimeType.toString(),
        'isUnauthorized': unauthorized,
        'statusCode': e is ApiException ? e.statusCode : null,
      }, hypothesisId: 'E');
      // #endregion
      
      state = state.copyWith(
        saving: false,
        requiresAuth: unauthorized,
        error: unauthorized ? null : e.toString(),
      );
      return e.toString();
    }
  }

  Future<String?> delete(int id) async {
    if (state.deleting) return null;
    state = state.copyWith(deleting: true, error: null);
    try {
      await _repo.delete(id);
      state = state.copyWith(
        deleting: false,
        items: state.items.where((addr) => addr.id != id).toList(),
      );
      return null;
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      state = state.copyWith(
        deleting: false,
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
