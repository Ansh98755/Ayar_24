import 'package:ayar_app/features/collection/model/product_review_models.dart';
import 'package:ayar_app/features/collection/repository/product_review_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_review_controller.g.dart';

class ProductReviewState {
  const ProductReviewState({
    required this.reviews,
    this.totalReviews = 0,
    this.averageRating = 0.0,
    this.allowCustomerReviews = true,
    this.canAddNewReview = true,
    this.canCurrentCustomerLeaveReview = true,
    this.loading = false,
    this.errorMessage,
    this.submitting = false,
    this.submitError,
  });

  final List<ProductReview> reviews;
  final int totalReviews;
  final double averageRating;
  final bool allowCustomerReviews;
  final bool canAddNewReview;
  final bool canCurrentCustomerLeaveReview;
  final bool loading;
  final String? errorMessage;
  final bool submitting;
  final String? submitError;

  bool get canAddReview =>
      allowCustomerReviews && canAddNewReview && canCurrentCustomerLeaveReview;

  ProductReviewState copyWith({
    List<ProductReview>? reviews,
    int? totalReviews,
    double? averageRating,
    bool? allowCustomerReviews,
    bool? canAddNewReview,
    bool? canCurrentCustomerLeaveReview,
    bool? loading,
    Object? errorMessage = _sentinel,
    bool? submitting,
    Object? submitError = _sentinel,
  }) {
    return ProductReviewState(
      reviews: reviews ?? this.reviews,
      totalReviews: totalReviews ?? this.totalReviews,
      averageRating: averageRating ?? this.averageRating,
      allowCustomerReviews: allowCustomerReviews ?? this.allowCustomerReviews,
      canAddNewReview: canAddNewReview ?? this.canAddNewReview,
      canCurrentCustomerLeaveReview:
          canCurrentCustomerLeaveReview ?? this.canCurrentCustomerLeaveReview,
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
    // Check if user is logged in before making API call
    final session = ref.read(appSessionControllerProvider);
    final isLoggedIn = session.valueOrNull?.loggedIn ?? false;
    
    if (!isLoggedIn) {
      // Don't load reviews if user is not logged in
      state = state.copyWith(
        loading: false,
        errorMessage: null,
        reviews: [],
        totalReviews: 0,
        averageRating: 0.0,
      );
      return;
    }
    
    state = state.copyWith(loading: true, errorMessage: null);
    
    try {
      final repo = ref.read(productReviewRepositoryProvider);
      final response = await repo.getProductReviews(productId);
      
      state = state.copyWith(
        reviews: response.reviews,
        totalReviews: response.totalReviews,
        averageRating: response.averageRating,
        allowCustomerReviews: response.allowCustomerReviews,
        canAddNewReview: response.canAddNewReview,
        canCurrentCustomerLeaveReview: response.canCurrentCustomerLeaveReview,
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
      final success = await repo.addProductReview(request);
      state = state.copyWith(submitting: false, submitError: null);

      if (success) {
        await _loadReviews(request.productId);
      }
      
      return success;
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
      final response = await repo.setProductReviewHelpfulness(
        SetReviewHelpfulnessRequest(
          productReviewId: reviewId,
          wasHelpful: wasHelpful,
        ),
      );
      
      if (response.success) {
        // Update the review in the list
        final updatedReviews = state.reviews.map((review) {
          if (review.id == reviewId) {
            final totalYes = response.totalYes ??
                (review.helpfulnessTotalYes ?? 0) + (wasHelpful ? 1 : 0);
            final totalNo = response.totalNo ??
                (review.helpfulnessTotalNo ?? 0) + (!wasHelpful ? 1 : 0);
            return review.copyWith(
              helpfulnessTotalYes: totalYes,
              helpfulnessTotalNo: totalNo,
              helpfulnessYes: wasHelpful ? true : review.helpfulnessYes,
              helpfulnessNo: !wasHelpful ? true : review.helpfulnessNo,
            );
          }
          return review;
        }).toList();
        
        state = state.copyWith(reviews: updatedReviews);
      }
      
      return response.success;
    } catch (error) {
      // Silently fail helpfulness updates - not critical
      return false;
    }
  }
}
