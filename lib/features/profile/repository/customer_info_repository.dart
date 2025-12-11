import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomerInfoRepository {
  CustomerInfoRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<CustomerInfo> getCustomerInfo() async {
    try {
      final response = await _dio.get(ApiEndpoints.getCustomerInfo);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CustomerInfo.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetCustomerInfo');
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load profile info');
    }
  }

  Future<CustomerInfo> updateCustomerInfo(
    CustomerInfoUpdateRequest request,
  ) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.updateCustomerInfo,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CustomerInfo.fromJson(data);
      }
      throw const ApiException('Unexpected response for UpdateCustomerInfo');
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to update profile');
    }
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final customerInfoRepositoryProvider = Provider<CustomerInfoRepository>((ref) {
  return CustomerInfoRepository(ref);
});
