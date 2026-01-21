/// Models for device list API
class DeviceModel {
  DeviceModel({
    required this.id,
    required this.customerId,
    required this.deviceTypeId,
    required this.deviceType,
    required this.deviceTypePicture,
    required this.deviceId,
    required this.deviceName,
    required this.active,
    required this.createdOnUtc,
    required this.lastActivityOnUtc,
    this.isCurrentDevice = false,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    // Safely parse DeviceTypeId - handle int, string, or null
    int parseDeviceTypeId() {
      final value = json['DeviceTypeId'];
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }

    // Safely parse CustomerId
    int parseCustomerId() {
      final value = json['CustomerId'];
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }

    return DeviceModel(
      id: (json['Id'] as num?)?.toInt().toString() ?? json['Id']?.toString() ?? '',
      customerId: parseCustomerId(),
      deviceTypeId: parseDeviceTypeId(),
      deviceType: json['DeviceType']?.toString() ?? '',
      deviceTypePicture: json['DeviceTypePicture']?.toString() ?? '',
      deviceId: json['DeviceId']?.toString() ?? '',
      deviceName: json['DeviceName']?.toString() ?? '',
      active: json['Active'] as bool? ?? false,
      createdOnUtc: json['CreatedOnUtc']?.toString() ?? '',
      lastActivityOnUtc: json['LastActivityOnUtc']?.toString() ?? '',
    );
  }

  final String id;
  final int customerId;
  final int deviceTypeId;
  final String deviceType;
  final String deviceTypePicture;
  final String deviceId;
  final String deviceName;
  final bool active;
  final String createdOnUtc;
  final String lastActivityOnUtc;
  final bool isCurrentDevice;

  DeviceModel copyWith({
    String? id,
    int? customerId,
    int? deviceTypeId,
    String? deviceType,
    String? deviceTypePicture,
    String? deviceId,
    String? deviceName,
    bool? active,
    String? createdOnUtc,
    String? lastActivityOnUtc,
    bool? isCurrentDevice,
  }) {
    return DeviceModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      deviceTypeId: deviceTypeId ?? this.deviceTypeId,
      deviceType: deviceType ?? this.deviceType,
      deviceTypePicture: deviceTypePicture ?? this.deviceTypePicture,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      active: active ?? this.active,
      createdOnUtc: createdOnUtc ?? this.createdOnUtc,
      lastActivityOnUtc: lastActivityOnUtc ?? this.lastActivityOnUtc,
      isCurrentDevice: isCurrentDevice ?? this.isCurrentDevice,
    );
  }

  /// Get display name for the device
  String get displayName {
    if (deviceName.isNotEmpty) {
      return deviceName;
    }
    return 'Unknown Device';
  }

  /// Get device type enum based on DeviceTypeId
  /// DeviceTypeId: 1 = Mobile (phone), others = Web (desktop/laptop)
  DeviceType get deviceTypeEnum {
    try {
      final typeId = deviceTypeId;
      switch (typeId) {
        case 1:
          return DeviceType.phone; // Mobile
        default:
          return DeviceType.desktop; // Web/Other devices
      }
    } catch (e) {
      // Fallback to desktop if there's any error
      return DeviceType.desktop;
    }
  }
}

enum DeviceType { phone, laptop, tablet, desktop }

class GetDevicesResponse {
  GetDevicesResponse({
    required this.success,
    required this.message,
    required this.devices,
  });

  factory GetDevicesResponse.fromJson(Map<String, dynamic> json) {
    final devices = <DeviceModel>[];
    if (json['data'] is List) {
      final dataList = json['data'] as List;
      devices.addAll(
        dataList.map((item) => DeviceModel.fromJson(item as Map<String, dynamic>)),
      );
    }
    return GetDevicesResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      devices: devices,
    );
  }

  final bool success;
  final String message;
  final List<DeviceModel> devices;
}
