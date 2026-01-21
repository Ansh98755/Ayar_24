import 'package:ayar_app/features/collection/controller/product_review_controller.dart';
import 'package:ayar_app/features/collection/model/product_review_models.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductReviewsSection extends ConsumerWidget {
  const ProductReviewsSection({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if user is logged in
    final session = ref.watch(appSessionControllerProvider);
    final isLoggedIn = session.valueOrNull?.loggedIn ?? false;

    // Only load reviews if user is logged in
    final reviewState =
        isLoggedIn
            ? ref.watch(productReviewControllerProvider(productId))
            : null;

    // If not logged in, don't show reviews section
    if (!isLoggedIn || reviewState == null) {
      return const SizedBox.shrink();
    }

    final canAddReview = reviewState.canAddReview;
    final totalReviews = reviewState.totalReviews;
    final averageRating = reviewState.averageRating;
    final headerLabel =
        totalReviews > 0 ? 'Reviews ($totalReviews)' : 'Reviews';
    final addReviewColor = canAddReview ? AyarTheme.gold : Colors.white38;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(headerLabel, style: AyarTheme.title.copyWith(fontSize: 24)),
            TextButton.icon(
              onPressed:
                  canAddReview
                      ? () => _showAddReviewSheet(context, ref, productId)
                      : null,
              icon: Icon(Icons.add, size: 24, color: addReviewColor),
              label: Text(
                'Add Review',
                style: AyarTheme.title.copyWith(
                  color: addReviewColor,
                  fontSize: 24,
                ),
              ),
            ),
          ],
        ),
        if (!reviewState.loading && totalReviews > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              _StarRating(rating: averageRating.round().clamp(0, 5).toInt()),
              const SizedBox(width: 8),
              Text(
                '${averageRating.toStringAsFixed(1)} ($totalReviews)',
                style: AyarTheme.hint.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        if (reviewState.loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: CircularProgressIndicator(color: AyarTheme.gold),
            ),
          )
        else if (reviewState.errorMessage != null)
          _ReviewError(
            message: reviewState.errorMessage!,
            onRetry:
                () =>
                    ref
                        .read(
                          productReviewControllerProvider(productId).notifier,
                        )
                        .refresh(),
          )
        else if (reviewState.reviews.isEmpty)
          _EmptyReviewsState(
            canAddReview: canAddReview,
            onAddReview: () => _showAddReviewSheet(context, ref, productId),
          )
        else
          ...reviewState.reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProductReviewCard(
                review: review,
                onHelpfulnessChanged: (wasHelpful) {
                  ref
                      .read(productReviewControllerProvider(productId).notifier)
                      .setHelpfulness(review.id, wasHelpful);
                },
              ),
            ),
          ),
      ],
    );
  }

  void _showAddReviewSheet(BuildContext context, WidgetRef ref, int productId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: AddReviewBottomSheet(productId: productId),
          ),
    );
  }
}

class ProductReviewCard extends ConsumerWidget {
  const ProductReviewCard({
    super.key,
    required this.review,
    required this.onHelpfulnessChanged,
  });

  final ProductReview review;
  final ValueChanged<bool> onHelpfulnessChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.displayName,
                      style: AyarTheme.title.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _StarRating(rating: review.rating),
                        const SizedBox(width: 8),
                        Text(
                          review.formattedDate,
                          style: AyarTheme.hint.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.title != null && review.title!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(review.title!, style: AyarTheme.title.copyWith(fontSize: 15)),
          ],
          if (review.reviewText != null && review.reviewText!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(review.reviewText!, style: AyarTheme.body),
          ],
          if (review.replyText != null && review.replyText!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ayar reply',
                    style: AyarTheme.hint.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review.replyText!,
                    style: AyarTheme.body.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed:
                    review.helpfulnessYes == true
                        ? null
                        : () => onHelpfulnessChanged(true),
                icon: Icon(
                  Icons.thumb_up,
                  size: 16,
                  color:
                      review.helpfulnessYes == true
                          ? AyarTheme.gold
                          : Colors.white70,
                ),
                label: Text(
                  '${review.helpfulnessTotalYes ?? 0}',
                  style: AyarTheme.body.copyWith(
                    color:
                        review.helpfulnessYes == true
                            ? AyarTheme.gold
                            : Colors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed:
                    review.helpfulnessNo == true
                        ? null
                        : () => onHelpfulnessChanged(false),
                icon: Icon(
                  Icons.thumb_down,
                  size: 16,
                  color:
                      review.helpfulnessNo == true
                          ? AyarTheme.gold
                          : Colors.white70,
                ),
                label: Text(
                  '${review.helpfulnessTotalNo ?? 0}',
                  style: AyarTheme.body.copyWith(
                    color:
                        review.helpfulnessNo == true
                            ? AyarTheme.gold
                            : Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          size: 16,
          color: index < rating ? AyarTheme.gold : Colors.white54,
        );
      }),
    );
  }
}

class _ReviewError extends StatelessWidget {
  const _ReviewError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: AyarTheme.danger),
          const SizedBox(height: 8),
          Text(
            message,
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: AyarTheme.body.copyWith(color: AyarTheme.gold),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReviewsState extends StatelessWidget {
  const _EmptyReviewsState({
    required this.onAddReview,
    required this.canAddReview,
  });

  final VoidCallback onAddReview;
  final bool canAddReview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Icon(Icons.reviews_outlined, size: 48, color: Colors.white54),
          const SizedBox(height: 12),
          Text('No reviews yet', style: AyarTheme.title.copyWith(fontSize: 18)),
          const SizedBox(height: 8),
          Text(
            'Be the first to review this product!',
            style: AyarTheme.body.copyWith(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          AyarButton(
            label: 'Write a Review',
            expanded: false,
            onPressed: canAddReview ? onAddReview : null,
          ),
        ],
      ),
    );
  }
}

class AddReviewBottomSheet extends ConsumerStatefulWidget {
  const AddReviewBottomSheet({super.key, required this.productId});

  final int productId;

  @override
  ConsumerState<AddReviewBottomSheet> createState() =>
      _AddReviewBottomSheetState();
}

class _AddReviewBottomSheetState extends ConsumerState<AddReviewBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _reviewController = TextEditingController();
  int _selectedRating = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewState = ref.watch(
      productReviewControllerProvider(widget.productId),
    );
    final submitting = _submitting || reviewState.submitting;

    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Write a Review',
                      style: AyarTheme.title.copyWith(fontSize: 20),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed:
                          submitting
                              ? null
                              : () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Rating',
                  style: AyarTheme.hint.copyWith(
                    color: Colors.white70,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 8),
                _RatingSelector(
                  rating: _selectedRating,
                  onRatingChanged: (rating) {
                    setState(() => _selectedRating = rating);
                  },
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  maxLines: 1,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Review Title',
                    labelStyle: AyarTheme.hint.copyWith(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.04),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: AyarTheme.gold.withOpacity(0.6),
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _reviewController,
                  maxLines: 5,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Your Review',
                    labelStyle: AyarTheme.hint.copyWith(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.04),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: AyarTheme.gold.withOpacity(0.6),
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please write a review';
                    }
                    return null;
                  },
                ),
                if (reviewState.submitError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    reviewState.submitError!,
                    style: AyarTheme.body.copyWith(color: AyarTheme.danger),
                  ),
                ],
                const SizedBox(height: 24),
                AyarButton(
                  label: 'Submit Review',
                  loading: submitting,
                  onPressed: submitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final request = AddProductReviewRequest(
      productId: widget.productId,
      rating: _selectedRating,
      reviewText: _reviewController.text.trim(),
      title: title.isEmpty ? null : title,
    );

    ref
        .read(productReviewControllerProvider(widget.productId).notifier)
        .addReview(request)
        .then((success) {
          if (success && mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Review submitted successfully!'),
                backgroundColor: AyarTheme.gold,
              ),
            );
          }
        });
  }
}

class _RatingSelector extends StatelessWidget {
  const _RatingSelector({required this.rating, required this.onRatingChanged});

  final int rating;
  final ValueChanged<int> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        final starRating = index + 1;
        return GestureDetector(
          onTap: () => onRatingChanged(starRating),
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              starRating <= rating ? Icons.star : Icons.star_border,
              size: 32,
              color: starRating <= rating ? AyarTheme.gold : Colors.white54,
            ),
          ),
        );
      }),
    );
  }
}
