import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/cart_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartRepository {
  CartRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<CartDto> getCart() async {
    try {
      final response = await _dio.get(ApiEndpoints.cartGet);
      final data = response.data;
      if (data is Map<String, dynamic>) return CartDto.fromJson(data);
      throw const ApiException('Unexpected response for GetCart');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load cart');
    }
  }

  Future<CartSummaryDto> getCartSummary() async {
    try {
      final response = await _dio.get(ApiEndpoints.cartSummary);
      final data = response.data;
      if (data is Map<String, dynamic>) return CartSummaryDto.fromJson(data);
      throw const ApiException('Unexpected response for GetCartSummary');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load cart summary');
    }
  }

  Future<CartDto> addToCart({
    required int productId,
    int quantity = 1,
    List<Map<String, dynamic>>? attributes,
    double? customerEnteredPrice,
  }) async {
    final payload = <String, dynamic>{
      'productId': productId,
      'quantity': quantity,
    };
    
    if (attributes != null && attributes.isNotEmpty) {
      payload['attributes'] = attributes;
    }
    
    if (customerEnteredPrice != null && customerEnteredPrice > 0) {
      payload['customerEnteredPrice'] = customerEnteredPrice;
    }

    try {
      final response = await _dio.post(ApiEndpoints.cartAdd, data: payload);
      final data = response.data;
      if (data is Map<String, dynamic>) return CartDto.fromJson(data);
      throw const ApiException('Unexpected response for AddToCart');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to add to cart');
    }
  }

  Future<CartDto> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) async {
    final payload = {'cartItemId': cartItemId, 'quantity': quantity};
    try {
      final response = await _dio.put(ApiEndpoints.cartUpdateItem, data: payload);
      final data = response.data;
      if (data is Map<String, dynamic>) return CartDto.fromJson(data);
      throw const ApiException('Unexpected response for UpdateCartItem');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to update cart item');
    }
  }

  Future<CartDto> removeCartItem(int cartItemId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.cartRemove(cartItemId));
      final data = response.data;
      if (data is Map<String, dynamic>) return CartDto.fromJson(data);
      // Some backends may return a boolean; treat non-map as empty cart.
      return CartDto.empty;
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to remove item');
    }
  }

  Future<CartDto> clearCart() async {
    try {
      final response = await _dio.delete(ApiEndpoints.cartClear);
      final data = response.data;
      if (data is Map<String, dynamic>) return CartDto.fromJson(data);
      return CartDto.empty;
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to clear cart');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final responseData = e.response?.data;
    String message = fallback;

    if (responseData is Map) {
      final rawMessage = responseData['message'];
      if (rawMessage is String && rawMessage.isNotEmpty) {
        message = rawMessage;
      } else if (rawMessage is List) {
        final parts = rawMessage.whereType<String>().where((part) => part.isNotEmpty);
        if (parts.isNotEmpty) {
          message = parts.join('\n');
        } else {
          message = rawMessage.map((part) => part?.toString()).whereType<String>().join('\n');
        }
      } else if (rawMessage != null) {
        message = rawMessage.toString();
      } else if (responseData['errors'] is List) {
        final errors =
            (responseData['errors'] as List).whereType<String>().toList();
        if (errors.isNotEmpty) {
          message = errors.join('\n');
        }
      }
    } else {
      message = e.message ?? fallback;
    }
    return ApiException(message, statusCode: status);
  }
}

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref),
);
