import 'package:ayar_app/features/device/model/device_registration_models.dart';
import 'package:ayar_app/features/device/repository/device_registration_repository.dart';
import 'package:ayar_app/features/device/service/device_info_service.dart';
import 'package:ayar_app/features/notifications/service/onesignal_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service to handle device registration in the background
/// 
/// This service ensures device registration happens:
/// 1. When the app opens for the first time
/// 2. After user login
/// 3. Runs in background without blocking UI
class DeviceRegistrationService {
  DeviceRegistrationService(this._ref);

  final Ref _ref;
  static const String _registrationKey = 'device_registered';
  static const String _lastDeviceIdKey = 'last_device_id';

  DeviceRegistrationRepository get _repository =>
      _ref.read(deviceRegistrationRepositoryProvider);
  DeviceInfoService get _deviceInfoService =>
      _ref.read(deviceInfoServiceProvider);

  /// Register device if not already registered or device ID changed
  /// 
  /// This method runs in the background and won't block the UI.
  /// It checks if the device was already registered and only registers
  /// if it's a new device or the device ID has changed.
  Future<void> registerDeviceIfNeeded() async {
    try {
      // Get device info
      final deviceInfo = await _deviceInfoService.getDeviceInfo();
      
      // Check if device was already registered
      final prefs = await SharedPreferences.getInstance();
      final lastDeviceId = prefs.getString(_lastDeviceIdKey);
      final isRegistered = prefs.getBool(_registrationKey) ?? false;
      
      // Register if not registered or device ID changed
      if (!isRegistered || lastDeviceId != deviceInfo.deviceId) {
        // Register device in background
        await _registerDevice(deviceInfo, prefs);
      } else {
        if (kDebugMode) {
          print('[DeviceRegistration] Device already registered: ${deviceInfo.deviceId}');
        }
      }
    } catch (e) {
      // Silently handle errors - don't block app startup
      if (kDebugMode) {
        print('[DeviceRegistration] Error: $e');
      }
    }
  }

  /// Force register device (useful after login)
  Future<void> registerDevice() async {
    try {
      final deviceInfo = await _deviceInfoService.getDeviceInfo();
      final prefs = await SharedPreferences.getInstance();
      await _registerDevice(deviceInfo, prefs);
    } catch (e) {
      // Silently handle errors
      if (kDebugMode) {
        print('[DeviceRegistration] Error during forced registration: $e');
      }
    }
  }

  Future<void> _registerDevice(
    RegisterDeviceRequest deviceInfo,
    SharedPreferences prefs,
  ) async {
    try {
      if (kDebugMode) {
        print('[DeviceRegistration] Registering device: ${deviceInfo.deviceId}');
      }

      // Attach OneSignal push token / player ID as subscriberId, if available
      final pushToken = OneSignalService.instance.pushToken;
      final playerId = OneSignalService.instance.playerId;
      final subscriberId = pushToken ?? playerId;

      final request = subscriberId == null
          ? deviceInfo
          : RegisterDeviceRequest(
              deviceId: deviceInfo.deviceId,
              platform: deviceInfo.platform,
              deviceModel: deviceInfo.deviceModel,
              osVersion: deviceInfo.osVersion,
              appVersion: deviceInfo.appVersion,
              deviceName: deviceInfo.deviceName,
              manufacturer: deviceInfo.manufacturer,
              subscriberId: subscriberId,
            );

      if (kDebugMode) {
        print('[DeviceRegistration] Using subscriberId (OneSignal): $subscriberId');
      }

      final response = await _repository.registerDevice(request);
      
      if (response.success) {
        // Save registration status
        await prefs.setBool(_registrationKey, true);
        await prefs.setString(_lastDeviceIdKey, deviceInfo.deviceId);
        
        if (kDebugMode) {
          print('[DeviceRegistration] Device registered successfully');
        }
      } else {
        if (kDebugMode) {
          print('[DeviceRegistration] Registration failed: ${response.message}');
        }
      }
    } catch (e) {
      // Don't throw - just log the error
      if (kDebugMode) {
        print('[DeviceRegistration] Registration error: $e');
      }
      rethrow;
    }
  }

  /// Clear registration status (useful for testing or logout)
  Future<void> clearRegistration() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_registrationKey);
    await prefs.remove(_lastDeviceIdKey);
  }
}

final deviceRegistrationServiceProvider =
    Provider<DeviceRegistrationService>((ref) {
  return DeviceRegistrationService(ref);
});
