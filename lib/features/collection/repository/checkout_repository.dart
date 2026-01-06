import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:dio/dio.dart';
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
      final response = await _dio.post(
        ApiEndpoints.checkoutSaveShippingAddress,
        data: request.toJson(),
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
      throw _wrapDioError(e, fallback: 'Failed to confirm order');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = (e.response?.data is Map &&
            (e.response?.data as Map)['message'] is String)
        ? (e.response?.data as Map)['message'] as String
        : e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref),
);

