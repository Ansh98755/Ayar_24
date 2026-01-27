import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/device/service/device_info_service.dart';
import 'package:ayar_app/features/profile/model/device_models.dart';
import 'package:ayar_app/features/profile/repository/device_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceState {
  DeviceState({
    required this.devices,
    required this.loading,
    this.error,
    this.hasLoaded = false,
    this.requiresAuth = false,
  });

  final List<DeviceModel> devices;
  final bool loading;
  final String? error;
  final bool hasLoaded;
  final bool requiresAuth;

  DeviceState copyWith({
    List<DeviceModel>? devices,
    bool? loading,
    String? error,
    bool? hasLoaded,
    bool? requiresAuth,
  }) {
    return DeviceState(
      devices: devices ?? this.devices,
      loading: loading ?? this.loading,
      error: error ?? this.error,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      requiresAuth: requiresAuth ?? this.requiresAuth,
    );
  }
}

class DeviceController extends StateNotifier<DeviceState> {
  DeviceController(this._ref) : super(DeviceState(devices: [], loading: false));

  final Ref _ref;

  DeviceRepository get _repository => _ref.read(deviceRepositoryProvider);
  DeviceInfoService get _deviceInfoService => _ref.read(deviceInfoServiceProvider);

  /// Load devices from API
  Future<void> load({bool force = false}) async {
    if (state.loading && !force) return;
    if (state.hasLoaded && !force) return;

    final session = _ref.read(appSessionControllerProvider).valueOrNull;
    if (session == null || !session.loggedIn) {
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        error: null,
        hasLoaded: true,
        devices: [],
      );
      return;
    }

    state = state.copyWith(loading: true, error: null, requiresAuth: false);

    try {
      final response = await _repository.getDevices();

      // Get current device ID to mark it
      final currentDeviceInfo = await _deviceInfoService.getDeviceInfo();

      // Mark current device
      final devices = response.devices.map((device) {
        final isCurrent = device.deviceId == currentDeviceInfo.deviceId;
        return device.copyWith(isCurrentDevice: isCurrent);
      }).toList();

      state = state.copyWith(
        devices: devices,
        loading: false,
        hasLoaded: true,
      );
    } on ApiException catch (e) {
      final unauthorized = e.statusCode == 401;
      state = state.copyWith(
        loading: false,
        error: unauthorized ? null : e.message,
        requiresAuth: unauthorized,
        hasLoaded: true,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'Failed to load devices: ${e.toString()}',
        hasLoaded: true,
      );
    }
  }
}

final deviceControllerProvider =
    StateNotifierProvider<DeviceController, DeviceState>((ref) {
  return DeviceController(ref);
});
