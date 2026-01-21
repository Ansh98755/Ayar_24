import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/product_details_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailsRepository {
  ProductDetailsRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<ProductDetails> getProductDetails(int productId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getProductDetails(productId),
      );
      final data = response.data;
      debugPrint('[ProductDetailsRepository] GetProductDetails response: $data');
      
      if (data is Map<String, dynamic>) {
        return ProductDetails.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetProductDetails');
    } on DioException catch (e) {
      debugPrint('[ProductDetailsRepository] GetProductDetails error: $e');
      throw _wrapDioError(e, fallback: 'Failed to load product details');
    }
  }

  Future<ProductAttributeChangeResponse> changeProductAttributes({
    required int productId,
    required List<Map<String, dynamic>> attributes,
    bool validateAttributeConditions = true,
    bool loadPicture = true,
  }) async {
    try {
      final payload = {
        'productId': productId,
        'validateAttributeConditions': validateAttributeConditions,
        'loadPicture': loadPicture,
        'attributes': attributes,
      };

      final response = await _dio.post(
        ApiEndpoints.productDetailsAttributeChange,
        data: payload,
      );
      final responseData = response.data;
      debugPrint('[ProductDetailsRepository] ProductDetailsAttributeChange response: $responseData');
      
      // Handle both wrapped and unwrapped responses
      Map<String, dynamic> data;
      if (responseData is Map<String, dynamic>) {
        if (responseData.containsKey('data') && responseData['data'] is Map<String, dynamic>) {
          data = responseData['data'] as Map<String, dynamic>;
        } else {
          data = responseData;
        }
        return ProductAttributeChangeResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for ProductDetailsAttributeChange');
    } on DioException catch (e) {
      debugPrint('[ProductDetailsRepository] ProductDetailsAttributeChange error: $e');
      throw _wrapDioError(e, fallback: 'Failed to update product attributes');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final productDetailsRepositoryProvider = Provider<ProductDetailsRepository>(
  (ref) => ProductDetailsRepository(ref),
);
