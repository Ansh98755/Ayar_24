import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/device/model/device_registration_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository for device registration API calls
class DeviceRegistrationRepository {
  DeviceRegistrationRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Registers the device with the backend
  ///
  /// This should be called when the app opens or on first-time login.
  /// The API call is made in the background and won't block the UI.
  Future<RegisterDeviceResponse> registerDevice(
    RegisterDeviceRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.registerDevice,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final dto = RegisterDeviceResponse.fromJson(data);
        if (!dto.success) {
          throw ApiException(
            dto.message.isEmpty ? 'Device registration failed' : dto.message,
          );
        }
        return dto;
      }
      throw const ApiException('Unexpected response from RegisterDevice');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to register device');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    if (e.response?.data is Map<String, dynamic>) {
      final data = e.response!.data as Map<String, dynamic>;
      final message = data['message'] as String?;
      if (message != null && message.isNotEmpty) {
        return ApiException(message);
      }
    }
    return ApiException(
      e.message ?? fallback,
    );
  }
}

final deviceRegistrationRepositoryProvider =
    Provider<DeviceRegistrationRepository>((ref) {
  return DeviceRegistrationRepository(ref);
});
