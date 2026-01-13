import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderRepository {
  OrderRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<OrderDto>> getCustomerOrders() async {
    try {
      debugPrint('[GET CUSTOMER ORDERS] Request started');
      debugPrint(
        '[GET CUSTOMER ORDERS] Endpoint: ${ApiEndpoints.getCustomerOrders}',
      );
      final response = await _dio.get(ApiEndpoints.getCustomerOrders);
      final data = response.data;
      debugPrint(
        '[GET CUSTOMER ORDERS] Response status: ${response.statusCode}',
      );
      debugPrint(
        '[GET CUSTOMER ORDERS] Response type: ${data.runtimeType}',
      );

      // Handle wrapped response structure: { "data": [ ... ] }
      List<dynamic>? ordersData;
      if (data is Map<String, dynamic>) {
        final success = data['success'] ?? data['Success'];
        final message = data['message'] ?? data['Message'];
        debugPrint('[GET CUSTOMER ORDERS] Success: $success');
        if (message != null) {
          debugPrint('[GET CUSTOMER ORDERS] Message: $message');
        }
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
        final parsed =
            ordersData
            .whereType<Map<String, dynamic>>()
            .map((item) => OrderDto.fromJson(item))
            .toList();
        debugPrint('[GET CUSTOMER ORDERS] Parsed orders: ${parsed.length}');
        return parsed;
      }
      debugPrint('[GET CUSTOMER ORDERS] No orders found in response.');
      return [];
    } on DioException catch (e) {
      debugPrint('[GET CUSTOMER ORDERS] DioException: ${e.message}');
      debugPrint('[GET CUSTOMER ORDERS] Response: ${e.response?.data}');
      throw _wrapDioError(e, 'Failed to load orders');
    } catch (e, stackTrace) {
      debugPrint('[GET CUSTOMER ORDERS] Unexpected error: $e');
      debugPrint('[GET CUSTOMER ORDERS] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<OrderDetailsDto> getOrderDetails(int orderId) async {
    try {
      debugPrint('[GET ORDER DETAILS] Request started');
      debugPrint(
        '[GET ORDER DETAILS] Endpoint: ${ApiEndpoints.getOrderDetails(orderId)}',
      );
      final response = await _dio.get(ApiEndpoints.getOrderDetails(orderId));
      final data = response.data;
      debugPrint(
        '[GET ORDER DETAILS] Response status: ${response.statusCode}',
      );
      debugPrint(
        '[GET ORDER DETAILS] Response type: ${data.runtimeType}',
      );

      // Handle wrapped response structure: { "data": { ... } }
      Map<String, dynamic>? orderData;
      if (data is Map<String, dynamic>) {
        final success = data['success'] ?? data['Success'];
        final message = data['message'] ?? data['Message'];
        debugPrint('[GET ORDER DETAILS] Success: $success');
        if (message != null) {
          debugPrint('[GET ORDER DETAILS] Message: $message');
        }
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
        debugPrint('[GET ORDER DETAILS] Parsing order details payload');
        return OrderDetailsDto.fromJson(orderData);
      }
      throw const ApiException('Unexpected response for GetOrderDetails');
    } on DioException catch (e) {
      debugPrint('[GET ORDER DETAILS] DioException: ${e.message}');
      debugPrint('[GET ORDER DETAILS] Response: ${e.response?.data}');
      throw _wrapDioError(e, 'Failed to load order details');
    } catch (e, stackTrace) {
      debugPrint('[GET ORDER DETAILS] Unexpected error: $e');
      debugPrint('[GET ORDER DETAILS] Stack trace: $stackTrace');
      rethrow;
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
