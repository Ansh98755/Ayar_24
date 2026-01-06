import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/product_review_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductReviewRepository {
  ProductReviewRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Gets all reviews for a product.
  Future<ProductReviewsResponse> getProductReviews(int productId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getProductReviews,
        queryParameters: {'productId': productId},
      );
      final data = _unwrapResponseData(response.data);
      debugPrint('[ProductReviewRepository] GetProductReviews response: $data');
      return ProductReviewsResponse.fromResponse(
        data,
        fallbackProductId: productId,
      );
    } on DioException catch (e) {
      debugPrint('[ProductReviewRepository] GetProductReviews error: $e');
      // If 404 or empty response, return empty list
      if (e.response?.statusCode == 404) {
        return ProductReviewsResponse.fromResponse(
          const [],
          fallbackProductId: productId,
        );
      }
      throw _wrapDioError(e, fallback: 'Failed to load product reviews');
    }
  }

  /// Adds a review for a product.
  /// Returns true on success.
  Future<bool> addProductReview(AddProductReviewRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.addProductReview,
        data: request.toJson(),
      );

      final data = _unwrapResponseData(response.data);
      debugPrint('[ProductReviewRepository] AddProductReview response: $data');
      return _isSuccessStatus(response.statusCode);
    } on DioException catch (e) {
      debugPrint('[ProductReviewRepository] AddProductReview error: $e');
      final errorMessage = e.response?.data?['message'] ?? 
                          e.response?.data?['Message'] ??
                          e.message;
      throw ApiException(
        errorMessage?.toString() ?? 'Failed to add product review',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Sets the helpfulness of a review (helpful or not helpful).
  /// Returns updated totals on success.
  Future<ReviewHelpfulnessResponse> setProductReviewHelpfulness(
    SetReviewHelpfulnessRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.setProductReviewHelpfulness,
        data: request.toJson(),
      );

      final data = _unwrapResponseData(response.data);
      debugPrint('[ProductReviewRepository] SetReviewHelpfulness response: $data');
      final success = _isSuccessStatus(response.statusCode);
      if (data is Map<String, dynamic>) {
        return ReviewHelpfulnessResponse.fromJson(
          data,
          fallbackSuccess: success,
        );
      }
      return ReviewHelpfulnessResponse(
        success: success,
      );
    } on DioException catch (e) {
      debugPrint('[ProductReviewRepository] SetReviewHelpfulness error: $e');
      final errorMessage = e.response?.data?['message'] ?? 
                          e.response?.data?['Message'] ??
                          e.message;
      throw ApiException(
        errorMessage?.toString() ?? 'Failed to set review helpfulness',
        statusCode: e.response?.statusCode,
      );
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }

  bool _isSuccessStatus(int? statusCode) {
    return statusCode != null && statusCode >= 200 && statusCode < 300;
  }

  dynamic _unwrapResponseData(dynamic data) {
    if (data is Map<String, dynamic>) {
      final success = data['success'] ?? data['Success'];
      if (success == false) {
        final message = data['message'] ?? data['Message'];
        throw ApiException(
          message?.toString() ?? 'Request failed',
        );
      }
      return data['data'] ?? data['Data'] ?? data;
    }
    return data;
  }
}

final productReviewRepositoryProvider = Provider<ProductReviewRepository>(
  (ref) => ProductReviewRepository(ref),
);
