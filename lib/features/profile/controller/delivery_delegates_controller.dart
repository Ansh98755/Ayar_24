import 'dart:io';

import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:ayar_app/features/profile/repository/delivery_delegate_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryDelegatesState {
  const DeliveryDelegatesState({
    this.delegates = const [],
    this.loading = false,
    this.saving = false,
    this.uploading = false,
    this.error,
    this.lastUploadGuid,
    this.lastUploadUrl,
    this.hasLoaded = false,
  });

  final List<DeliveryDelegate> delegates;
  final bool loading;
  final bool saving;
  final bool uploading;
  final String? error;
  final String? lastUploadGuid;
  final String? lastUploadUrl;
  final bool hasLoaded;

  DeliveryDelegatesState copyWith({
    List<DeliveryDelegate>? delegates,
    bool? loading,
    bool? saving,
    bool? uploading,
    Object? error = _sentinel,
    String? lastUploadGuid,
    String? lastUploadUrl,
    bool? hasLoaded,
  }) {
    return DeliveryDelegatesState(
      delegates: delegates ?? this.delegates,
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      uploading: uploading ?? this.uploading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      lastUploadGuid: lastUploadGuid ?? this.lastUploadGuid,
      lastUploadUrl: lastUploadUrl ?? this.lastUploadUrl,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class DeliveryDelegatesController
    extends StateNotifier<DeliveryDelegatesState> {
  DeliveryDelegatesController(this._ref)
    : super(const DeliveryDelegatesState());

  final Ref _ref;

  DeliveryDelegateRepository get _repo =>
      _ref.read(deliveryDelegateRepositoryProvider);

  Future<void> loadDelegates({bool force = false}) async {
    if (state.loading || (state.hasLoaded && !force)) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final list = await _repo.getDelegates();
      state = state.copyWith(loading: false, delegates: list, hasLoaded: true);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<bool> saveDelegate({
    int? id,
    required String fullName,
    required String phone,
    required String dialCode,
    String? downloadGuid,
  }) async {
    if (state.saving) {
      debugPrint('[DeliveryDelegatesController] Already saving, skipping');
      return false;
    }

    debugPrint(
      '[DeliveryDelegatesController] Saving delegate - id: $id, fullName: $fullName, phone: $phone',
    );
    debugPrint(
      '[DeliveryDelegatesController] downloadGuid from param: $downloadGuid',
    );
    debugPrint(
      '[DeliveryDelegatesController] downloadGuid from state: ${state.lastUploadGuid}',
    );

    state = state.copyWith(saving: true, error: null);
    try {
      // Use the provided downloadGuid or the one from state (from upload)
      final guidToUse = downloadGuid ?? state.lastUploadGuid;
      debugPrint(
        '[DeliveryDelegatesController] Using downloadGuid: $guidToUse',
      );

      final result =
          id == null
              ? await _repo.addDelegate(
                fullName: fullName,
                phone: phone,
                dialCode: dialCode,
                downloadGuid: guidToUse,
              )
              : await _repo.updateDelegate(
                id: id,
                fullName: fullName,
                phone: phone,
                dialCode: dialCode,
                downloadGuid: guidToUse,
              );

      debugPrint(
        '[DeliveryDelegatesController] Delegate saved successfully - id: ${result.id}',
      );

      // After successfully adding/updating, refresh the list from server
      // to ensure we have the latest data
      debugPrint('[DeliveryDelegatesController] Refreshing delegates list...');
      await loadDelegates(force: true);
      debugPrint(
        '[DeliveryDelegatesController] Delegates list refreshed - count: ${state.delegates.length}',
      );

      // Clear upload state after successful save
      state = state.copyWith(
        saving: false,
        lastUploadGuid: null,
        lastUploadUrl: null,
      );
      return true;
    } catch (e) {
      debugPrint('[DeliveryDelegatesController] Error saving delegate: $e');
      state = state.copyWith(saving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> deleteDelegate(int id) async {
    if (state.saving) return false;
    state = state.copyWith(saving: true, error: null);
    try {
      await _repo.deleteDelegate(id);
      state = state.copyWith(
        delegates:
            state.delegates.where((delegate) => delegate.id != id).toList(),
        saving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(saving: false, error: e.toString());
      return false;
    }
  }

  /// Clears last upload state. Call when the add/edit delegate sheet is closed
  /// so the next open does not show a previous unsaved upload.
  void clearLastUpload() {
    if (state.lastUploadGuid != null || state.lastUploadUrl != null) {
      // copyWith(null) keeps current value; replace state so we can set null
      state = DeliveryDelegatesState(
        delegates: state.delegates,
        loading: state.loading,
        saving: state.saving,
        uploading: state.uploading,
        error: state.error,
        lastUploadGuid: null,
        lastUploadUrl: null,
        hasLoaded: state.hasLoaded,
      );
    }
  }

  Future<String?> uploadDocument(File file) async {
    if (state.uploading) {
      debugPrint(
        '[DeliveryDelegatesController] Already uploading, returning cached guid: ${state.lastUploadGuid}',
      );
      return state.lastUploadGuid;
    }

    debugPrint(
      '[DeliveryDelegatesController] Uploading document: ${file.path}',
    );
    state = state.copyWith(uploading: true, error: null);
    try {
      final response = await _repo.uploadDocument(file);
      debugPrint(
        '[DeliveryDelegatesController] Upload successful - DownloadGuid: ${response.downloadGuid}, DownloadUrl: ${response.downloadUrl}',
      );

      state = state.copyWith(
        uploading: false,
        lastUploadGuid: response.downloadGuid,
        lastUploadUrl: response.downloadUrl,
      );
      return response.downloadGuid;
    } catch (e) {
      debugPrint('[DeliveryDelegatesController] Upload failed: $e');
      state = state.copyWith(uploading: false, error: e.toString());
      return null;
    }
  }
}

final deliveryDelegatesControllerProvider =
    StateNotifierProvider<DeliveryDelegatesController, DeliveryDelegatesState>((
      ref,
    ) {
      return DeliveryDelegatesController(ref);
    });
