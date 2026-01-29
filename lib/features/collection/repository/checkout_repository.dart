import 'dart:convert';
import 'dart:io';
import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckoutRepository {
  CheckoutRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Get checkout initialization data
  Future<CheckoutDto> getCheckout() async {
    try {
      final response = await _dio.get(ApiEndpoints.checkoutGet);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetCheckout');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load checkout');
    }
  }

  /// Save billing address
  Future<CheckoutResponseDto> saveBillingAddress(
    SaveBillingAddressRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.checkoutSaveBillingAddress,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutResponseDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for SaveBillingAddress');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to save billing address');
    }
  }

  /// Get shipping address
  Future<CheckoutShippingAddressDto> getShippingAddress() async {
    try {
      final response = await _dio.get(ApiEndpoints.checkoutGetShippingAddress);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutShippingAddressDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetShippingAddress');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load shipping address');
    }
  }

  /// Save shipping address
  Future<CheckoutResponseDto> saveShippingAddress(
    SaveShippingAddressRequestDto request,
  ) async {
    try {
      final requestBody = request.toJson();
      debugPrint(
        '[CHECKOUT_REPO] ========== SaveShippingAddress API Call ==========',
      );
      debugPrint(
        '[CHECKOUT_REPO] Endpoint: ${ApiEndpoints.checkoutSaveShippingAddress}',
      );
      debugPrint('[CHECKOUT_REPO] Complete Request Body (JSON):');
      try {
        final jsonString = const JsonEncoder.withIndent(
          '  ',
        ).convert(requestBody);
        debugPrint('[CHECKOUT_REPO] $jsonString');
      } catch (e) {
        debugPrint('[CHECKOUT_REPO] ${requestBody.toString()}');
      }
      debugPrint(
        '[CHECKOUT_REPO] ===================================================',
      );

      final response = await _dio.post(
        ApiEndpoints.checkoutSaveShippingAddress,
        data: requestBody,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutResponseDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for SaveShippingAddress');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to save shipping address');
    }
  }

  /// Get shipping methods
  Future<CheckoutShippingMethodDto> getShippingMethods() async {
    try {
      final response = await _dio.get(ApiEndpoints.checkoutGetShippingMethods);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutShippingMethodDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetShippingMethods');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load shipping methods');
    }
  }

  /// Save shipping method
  Future<CheckoutResponseDto> saveShippingMethod(
    SaveShippingMethodRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.checkoutSaveShippingMethod,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutResponseDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for SaveShippingMethod');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to save shipping method');
    }
  }

  /// Get payment methods
  Future<CheckoutPaymentMethodDto> getPaymentMethods() async {
    try {
      final response = await _dio.get(ApiEndpoints.checkoutGetPaymentMethods);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutPaymentMethodDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetPaymentMethods');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load payment methods');
    }
  }

  /// Save payment method
  Future<CheckoutResponseDto> savePaymentMethod(
    SavePaymentMethodRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.checkoutSavePaymentMethod,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutResponseDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for SavePaymentMethod');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to save payment method');
    }
  }

  /// Confirm order
  Future<CheckoutResponseDto> confirmOrder(
    ConfirmOrderRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.checkoutConfirmOrder,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CheckoutResponseDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for ConfirmOrder');
    } on DioException catch (e) {
      // For 400 errors, try to parse response as CheckoutResponseDto
      if (e.response?.statusCode == 400 &&
          e.response?.data is Map<String, dynamic>) {
        try {
          return CheckoutResponseDto.fromJson(
            e.response!.data as Map<String, dynamic>,
          );
        } catch (_) {
          // If parsing fails, fall through to _wrapDioError
        }
      }
      throw _wrapDioError(e, fallback: 'Failed to confirm order');
    }
  }

  /// Upload document
  Future<UploadDocumentResponseDto> uploadDocument(File file) async {
    try {
      debugPrint('[UPLOAD DOCUMENT] Starting upload: ${file.path}');

      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
        'allowedExtensions': '',
        'maxFileSizeMB': '10',
      });

      final response = await _dio.post(
        ApiEndpoints.uploadDocument,
        data: formData,
      );

      final data = response.data;
      debugPrint('[UPLOAD DOCUMENT] Response: $data');

      if (data is Map<String, dynamic>) {
        return UploadDocumentResponseDto.fromJson(data);
      }
      throw const ApiException('Unexpected response for UploadDocument');
    } on DioException catch (e) {
      debugPrint('[UPLOAD DOCUMENT] Error: ${e.message}');
      throw _wrapDioError(e, fallback: 'Failed to upload document');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message =
        (e.response?.data is Map &&
                (e.response?.data as Map)['message'] is String)
            ? (e.response?.data as Map)['message'] as String
            : e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref),
);
