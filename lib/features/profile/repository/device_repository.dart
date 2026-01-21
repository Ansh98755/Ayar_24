import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/model/device_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository for device-related API calls
class DeviceRepository {
  DeviceRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Get list of devices registered for the current user
  Future<GetDevicesResponse> getDevices() async {
    try {
      final response = await _dio.get(ApiEndpoints.getDevices);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final dto = GetDevicesResponse.fromJson(data);
        if (!dto.success) {
          throw ApiException(
            dto.message.isEmpty ? 'Failed to get devices' : dto.message,
          );
        }
        return dto;
      }
      throw const ApiException('Unexpected response from GetDevices');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to get devices');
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

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return DeviceRepository(ref);
});
