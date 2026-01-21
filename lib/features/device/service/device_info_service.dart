import 'dart:io';
import 'package:ayar_app/features/device/model/device_registration_models.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Service to collect device information for registration
class DeviceInfoService {
  DeviceInfoService();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  PackageInfo? _packageInfo;

  /// Initialize package info (should be called once)
  Future<void> initialize() async {
    _packageInfo ??= await PackageInfo.fromPlatform();
  }

  /// Get device information for registration
  Future<RegisterDeviceRequest> getDeviceInfo() async {
    await initialize();

    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      return RegisterDeviceRequest(
        deviceId: androidInfo.id,
        platform: 'Android',
        deviceModel: androidInfo.model,
        osVersion: 'Android ${androidInfo.version.release}',
        appVersion: _packageInfo?.version ?? '1.0.0',
        deviceName: androidInfo.device,
        manufacturer: androidInfo.manufacturer,
      );
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      return RegisterDeviceRequest(
        deviceId: iosInfo.identifierForVendor ?? 'unknown',
        platform: 'iOS',
        deviceModel: iosInfo.model,
        osVersion: '${iosInfo.systemName} ${iosInfo.systemVersion}',
        appVersion: _packageInfo?.version ?? '1.0.0',
        deviceName: iosInfo.name,
        manufacturer: 'Apple',
      );
    } else {
      // Fallback for other platforms
      return RegisterDeviceRequest(
        deviceId: 'unknown',
        platform: Platform.operatingSystem,
        deviceModel: 'Unknown',
        osVersion: Platform.operatingSystemVersion,
        appVersion: _packageInfo?.version ?? '1.0.0',
      );
    }
  }
}

final deviceInfoServiceProvider = Provider<DeviceInfoService>((ref) {
  return DeviceInfoService();
});
