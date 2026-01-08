import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderRepository {
  OrderRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<OrderDto>> getCustomerOrders() async {
    try {
      final response = await _dio.get(ApiEndpoints.getCustomerOrders);
      final data = response.data;

      // Handle wrapped response structure: { "data": [ ... ] }
      List<dynamic>? ordersData;
      if (data is Map<String, dynamic>) {
        // Check if response is wrapped in a "data" field
        if (data.containsKey('data') && data['data'] is List) {
          ordersData = data['data'] as List;
        } else if (data.containsKey('Data') && data['Data'] is List) {
          ordersData = data['Data'] as List;
        }
      } else if (data is List) {
        ordersData = data;
      }

      if (ordersData != null) {
        return ordersData
            .whereType<Map<String, dynamic>>()
            .map((item) => OrderDto.fromJson(item))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load orders');
    }
  }

  Future<OrderDetailsDto> getOrderDetails(int orderId) async {
    try {
      final response = await _dio.get(ApiEndpoints.getOrderDetails(orderId));
      final data = response.data;

      // Handle wrapped response structure: { "data": { ... } }
      Map<String, dynamic>? orderData;
      if (data is Map<String, dynamic>) {
        // Check if response is wrapped in a "data" field
        if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
          orderData = data['data'] as Map<String, dynamic>;
        } else if (data.containsKey('Data') && data['Data'] is Map<String, dynamic>) {
          orderData = data['Data'] as Map<String, dynamic>;
        } else {
          // Response is not wrapped, use data directly
          orderData = data;
        }
      }

      if (orderData != null) {
        return OrderDetailsDto.fromJson(orderData);
      }
      throw const ApiException('Unexpected response for GetOrderDetails');
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load order details');
    }
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref);
});
