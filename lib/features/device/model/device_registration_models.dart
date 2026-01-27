/// Models for device registration API
class RegisterDeviceRequest {
  RegisterDeviceRequest({
    required this.deviceId,
    required this.platform,
    required this.deviceModel,
    required this.osVersion,
    required this.appVersion,
    this.deviceName,
    this.manufacturer,
    this.subscriberId,
  });

  final String deviceId;
  final String platform; // "iOS" or "Android"
  final String deviceModel;
  final String osVersion;
  final String appVersion;
  final String? deviceName;
  final String? manufacturer;
   /// Push notification subscriber ID (OneSignal push token / player ID)
  final String? subscriberId;

  Map<String, dynamic> toJson() {
    return {
      'DeviceId': deviceId,
      'Platform': platform,
      'DeviceModel': deviceModel,
      'OSVersion': osVersion,
      'AppVersion': appVersion,
      if (deviceName != null) 'DeviceName': deviceName,
      if (manufacturer != null) 'Manufacturer': manufacturer,
      if (subscriberId != null) 'SubscriberId': subscriberId,
    };
  }
}

class RegisterDeviceResponse {
  RegisterDeviceResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory RegisterDeviceResponse.fromJson(Map<String, dynamic> json) {
    return RegisterDeviceResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'],
    );
  }

  final bool success;
  final String message;
  final dynamic data;
}
