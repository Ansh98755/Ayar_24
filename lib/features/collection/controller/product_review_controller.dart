import 'package:ayar_app/features/collection/model/product_review_models.dart';
import 'package:ayar_app/features/collection/repository/product_review_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_review_controller.g.dart';

class ProductReviewState {
  const ProductReviewState({
    required this.reviews,
    this.loading = false,
    this.errorMessage,
    this.submitting = false,
    this.submitError,
  });

  final List<ProductReview> reviews;
  final bool loading;
  final String? errorMessage;
  final bool submitting;
  final String? submitError;

  ProductReviewState copyWith({
    List<ProductReview>? reviews,
    bool? loading,
    Object? errorMessage = _sentinel,
    bool? submitting,
    Object? submitError = _sentinel,
  }) {
    return ProductReviewState(
      reviews: reviews ?? this.reviews,
      loading: loading ?? this.loading,
      errorMessage:
          identical(errorMessage, _sentinel)
              ? this.errorMessage
              : errorMessage as String?,
      submitting: submitting ?? this.submitting,
      submitError:
          identical(submitError, _sentinel)
              ? this.submitError
              : submitError as String?,
    );
  }

  static const _sentinel = Object();
}

/// Controller for managing product reviews.
/// 
/// This provider automatically loads reviews when a product ID is provided.
/// 
/// Usage:
/// ```dart
/// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
/// ```
@Riverpod(keepAlive: true)
class ProductReviewController extends _$ProductReviewController {
  @override
  ProductReviewState build(int productId) {
    // Start with empty state and load asynchronously
    final initial = const ProductReviewState(reviews: [], loading: true);
    Future.microtask(() => _loadReviews(productId));
    return initial;
  }

  /// Refreshes the reviews for the current product.
  Future<void> refresh() async {
    // Get productId from the build parameter
    await _loadReviews(productId);
  }

  /// Loads reviews for a given product ID.
  Future<void> _loadReviews(int productId) async {
    state = state.copyWith(loading: true, errorMessage: null);
    
    try {
      final repo = ref.read(productReviewRepositoryProvider);
      final reviews = await repo.getProductReviews(productId);
      
      state = state.copyWith(
        reviews: reviews,
        loading: false,
      );
    } catch (error) {
      state = state.copyWith(
        loading: false,
        errorMessage: '$error',
      );
    }
  }

  /// Adds a new review for the product.
  Future<bool> addReview(AddProductReviewRequest request) async {
    state = state.copyWith(submitting: true, submitError: null);
    
    try {
      final repo = ref.read(productReviewRepositoryProvider);
      final newReview = await repo.addProductReview(request);
      
      // Add the new review to the list and refresh
      final updatedReviews = [newReview, ...state.reviews];
      state = state.copyWith(
        reviews: updatedReviews,
        submitting: false,
      );
      
      // Optionally refresh to get the full list from server
      await _loadReviews(request.productId);
      
      return true;
    } catch (error) {
      state = state.copyWith(
        submitting: false,
        submitError: '$error',
      );
      return false;
    }
  }

  /// Sets the helpfulness of a review.
  Future<bool> setHelpfulness(int reviewId, bool wasHelpful) async {
    try {
      final repo = ref.read(productReviewRepositoryProvider);
      final success = await repo.setProductReviewHelpfulness(
        SetReviewHelpfulnessRequest(
          reviewId: reviewId,
          wasHelpful: wasHelpful,
        ),
      );
      
      if (success) {
        // Update the review in the list
        final updatedReviews = state.reviews.map((review) {
          if (review.id == reviewId) {
            return ProductReview(
              id: review.id,
              productId: review.productId,
              customerId: review.customerId,
              customerName: review.customerName,
              reviewText: review.reviewText,
              rating: review.rating,
              isApproved: review.isApproved,
              createdOnUtc: review.createdOnUtc,
              helpfulnessTotalYes: wasHelpful 
                  ? (review.helpfulnessTotalYes ?? 0) + 1
                  : review.helpfulnessTotalYes,
              helpfulnessTotalNo: !wasHelpful
                  ? (review.helpfulnessTotalNo ?? 0) + 1
                  : review.helpfulnessTotalNo,
              helpfulnessYes: wasHelpful ? true : review.helpfulnessYes,
              helpfulnessNo: !wasHelpful ? true : review.helpfulnessNo,
            );
          }
          return review;
        }).toList();
        
        state = state.copyWith(reviews: updatedReviews);
      }
      
      return success;
    } catch (error) {
      // Silently fail helpfulness updates - not critical
      return false;
    }
  }
}

