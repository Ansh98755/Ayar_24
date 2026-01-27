import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomerInfoRepository {
  CustomerInfoRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<CustomerInfo> getCustomerInfo() async {
    try {
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] getCustomerInfo request');
      }
      final response = await _dio.get(ApiEndpoints.getCustomerInfo);
      final data = response.data;
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] getCustomerInfo response status=${response.statusCode} data=$data');
      }

      // Handle wrapped response structure: { "data": { ... } }
      Map<String, dynamic>? customerData;
      if (data is Map<String, dynamic>) {
        // Check if response is wrapped in a "data" field
        if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
          customerData = data['data'] as Map<String, dynamic>;
        } else {
          // Response is not wrapped, use data directly
          customerData = data;
        }
      }

      if (customerData != null) {
        final info = CustomerInfo.fromJson(customerData);
        if (kDebugMode) {
          debugPrint('[CustomerInfoRepo] getCustomerInfo parsed fullName=${info.fullName} pictureUrl=${info.pictureUrl}');
        }
        return info;
      }
      throw const ApiException('Unexpected response for GetCustomerInfo');
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] getCustomerInfo error: $e');
      }
      throw _wrapDioError(e, 'Failed to load profile info');
    }
  }

  Future<CustomerInfo> updateCustomerInfo(
    CustomerInfoUpdateRequest request,
  ) async {
    try {
      final body = request.toJson();
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] updateCustomerInfo request body=$body');
      }
      final response = await _dio.post(
        ApiEndpoints.updateCustomerInfo,
        data: body,
      );
      final data = response.data;
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] updateCustomerInfo response status=${response.statusCode} data=$data');
      }

      // Handle wrapped response: { "data": { ... } } or { "success": true, "message": "..." }
      Map<String, dynamic>? customerData;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
          customerData = data['data'] as Map<String, dynamic>;
        } else if (!(data['success'] == true && data['message'] != null)) {
          customerData = data;
        }
      }

      if (customerData != null) {
        final info = CustomerInfo.fromJson(customerData);
        if (kDebugMode) {
          debugPrint('[CustomerInfoRepo] updateCustomerInfo parsed fullName=${info.fullName}');
        }
        return info;
      }
      // API returned only success/message; refetch to get updated info
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] updateCustomerInfo no customerData in response, refetching getCustomerInfo');
      }
      final refetched = await getCustomerInfo();
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] updateCustomerInfo after refetch fullName=${refetched.fullName}');
      }
      return refetched;
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('[CustomerInfoRepo] updateCustomerInfo error: $e');
      }
      throw _wrapDioError(e, 'Failed to update profile');
    }
  }

  Future<void> updateProfilePicture(String filePath) async {
    const prefix = '[CustomerInfoRepo] updateProfilePicture';
    try {
      final fileName = filePath.split(RegExp(r'[/\\]')).last;
      if (kDebugMode) {
        debugPrint('$prefix request url=${ApiEndpoints.updateCustomerProfilePicture} filePath=$filePath fileName=$fileName');
      }
      final formData = FormData.fromMap({
        'profilePicture': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });
      final response = await _dio.post(
        ApiEndpoints.updateCustomerProfilePicture,
        data: formData,
      );
      if (kDebugMode) {
        debugPrint('$prefix response statusCode=${response.statusCode} statusMessage=${response.statusMessage}');
        debugPrint('$prefix response data=${response.data}');
        debugPrint('$prefix response dataType=${response.data.runtimeType}');
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('$prefix DioException type=${e.type} message=${e.message}');
        debugPrint('$prefix error response statusCode=${e.response?.statusCode} statusMessage=${e.response?.statusMessage}');
        debugPrint('$prefix error response data=${e.response?.data}');
      }
      throw _wrapDioError(e, 'Failed to update profile picture');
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
