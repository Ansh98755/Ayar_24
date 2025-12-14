import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/product_review_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductReviewRepository {
  ProductReviewRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Gets all reviews for a product.
  /// Returns an empty list if no reviews exist.
  Future<List<ProductReview>> getProductReviews(int productId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getProductReviews(productId),
      );
      final data = response.data;
      
      List? reviewsList;
      if (data is List) {
        reviewsList = data;
      } else if (data is Map<String, dynamic>) {
        reviewsList = data['items'] ?? 
                      data['Items'] ?? 
                      data['reviews'] ?? 
                      data['Reviews'] ??
                      data['data'];
      }
      
      if (reviewsList is List) {
        return reviewsList
            .whereType<Map<String, dynamic>>()
            .map(ProductReview.fromJson)
            .toList();
      }
      
      // Return empty list if no reviews found
      return const <ProductReview>[];
    } on DioException catch (e) {
      // If 404 or empty response, return empty list
      if (e.response?.statusCode == 404) {
        return const <ProductReview>[];
      }
      throw _wrapDioError(e, fallback: 'Failed to load product reviews');
    }
  }

  /// Adds a review for a product.
  /// Returns the created review on success.
  Future<ProductReview> addProductReview(AddProductReviewRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.addProductReview,
        data: request.toJson(),
      );
      
      final data = response.data;
      if (data is Map<String, dynamic>) {
        // Some APIs return the review directly, others wrap it
        final reviewData = data['review'] ?? 
                          data['Review'] ?? 
                          data['data'] ?? 
                          data;
        if (reviewData is Map<String, dynamic>) {
          return ProductReview.fromJson(reviewData);
        }
      }
      
      // If response doesn't contain review, create a minimal one
      // This handles APIs that just return success
      throw const ApiException('Unexpected response from AddProductReview');
    } on DioException catch (e) {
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
  /// Returns true on success.
  Future<bool> setProductReviewHelpfulness(SetReviewHelpfulnessRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.setProductReviewHelpfulness,
        data: request.toJson(),
      );
      
      // Most APIs return success status in response
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final success = data['success'] ?? 
                       data['Success'] ?? 
                       data['isSuccess'] ??
                       true;
        return success is bool ? success : true;
      }
      
      // If no explicit success field, assume success for 2xx status codes
      return response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300;
    } on DioException catch (e) {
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
}

final productReviewRepositoryProvider = Provider<ProductReviewRepository>(
  (ref) => ProductReviewRepository(ref),
);

