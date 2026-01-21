class ReviewTypeRating {
  const ReviewTypeRating({
    required this.reviewTypeId,
    required this.rating,
    this.name,
  });

  final int reviewTypeId;
  final int rating;
  final String? name;

  factory ReviewTypeRating.fromJson(Map<String, dynamic> json) {
    int _int(dynamic value) =>
        value is int ? value : (value is num ? value.toInt() : int.tryParse('$value') ?? 0);

    return ReviewTypeRating(
      reviewTypeId: _int(json['ReviewTypeId'] ?? json['reviewTypeId']),
      name: json['Name'] ?? json['name'] as String?,
      rating: _int(json['Rating'] ?? json['rating']),
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'reviewTypeId': reviewTypeId,
      'rating': rating,
    };
  }
}

class ProductReview {
  const ProductReview({
    required this.id,
    required this.productId,
    required this.customerId,
    this.customerName,
    this.customerAvatarUrl,
    this.title,
    this.reviewText,
    this.replyText,
    required this.rating,
    this.isApproved = true,
    this.createdOnUtc,
    this.writtenOnStr,
    this.helpfulnessTotalYes,
    this.helpfulnessTotalNo,
    this.helpfulnessYes,
    this.helpfulnessNo,
    this.additionalReviewTypes,
  });

  final int id;
  final int productId;
  final int customerId;
  final String? customerName;
  final String? customerAvatarUrl;
  final String? title;
  final String? reviewText;
  final String? replyText;
  final int rating; // Typically 1-5
  final bool isApproved;
  final DateTime? createdOnUtc;
  final String? writtenOnStr;
  final int? helpfulnessTotalYes;
  final int? helpfulnessTotalNo;
  final bool? helpfulnessYes; // User's vote (true = helpful, false = not helpful, null = no vote)
  final bool? helpfulnessNo;
  final List<ReviewTypeRating>? additionalReviewTypes;

  String get displayName => customerName ?? 'Anonymous Customer';

  String get formattedDate {
    final formatted = writtenOnStr?.trim();
    if (formatted != null && formatted.isNotEmpty) return formatted;
    final created = createdOnUtc;
    if (created == null) return '';

    final now = DateTime.now();
    final difference = now.difference(created);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
      }
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    }
  }

  factory ProductReview.fromJson(
    Map<String, dynamic> json, {
    int? fallbackProductId,
  }) {
    int _int(dynamic value) =>
        value is int ? value : (value is num ? value.toInt() : int.tryParse('$value') ?? 0);

    int? _nullableInt(dynamic value) {
      if (value == null) return null;
      return _int(value);
    }

    double _double(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse('$value') ?? 0.0;
    }

    bool _bool(dynamic value) =>
        value is bool ? value : (value is num ? value != 0 : '$value'.toLowerCase() == 'true');

    DateTime? _dateTime(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value);
      }
      return null;
    }

    final additionalTypes = json['AdditionalReviewTypes'] ?? json['additionalReviewTypes'];
    final additionalReviewTypes = additionalTypes is List
        ? additionalTypes
            .whereType<Map<String, dynamic>>()
            .map(ReviewTypeRating.fromJson)
            .toList()
        : null;

    return ProductReview(
      id: _int(json['Id'] ?? json['id']),
      productId: _int(json['ProductId'] ?? json['productId'] ?? fallbackProductId),
      customerId: _int(json['CustomerId'] ?? json['customerId']),
      customerName: json['CustomerName'] ?? json['customerName'] as String?,
      customerAvatarUrl: json['CustomerAvatarUrl'] ?? json['customerAvatarUrl'] as String?,
      title: json['Title'] ?? json['title'] as String?,
      reviewText: json['ReviewText'] ??
          json['reviewText'] ??
          json['Review'] ??
          json['review'] as String?,
      replyText: json['ReplyText'] ?? json['replyText'] as String?,
      rating: _int(_double(json['Rating'] ?? json['rating'])),
      isApproved: _bool(json['IsApproved'] ?? json['isApproved'] ?? true),
      createdOnUtc: _dateTime(
        json['CreatedOnUtc'] ??
            json['createdOnUtc'] ??
            json['CreatedOn'] ??
            json['createdOn'],
      ),
      writtenOnStr: json['WrittenOnStr'] ?? json['writtenOnStr'] as String?,
      helpfulnessTotalYes: _nullableInt(
        json['HelpfulnessTotalYes'] ??
            json['helpfulnessTotalYes'] ??
            json['HelpfulYesTotal'] ??
            json['helpfulYesTotal'],
      ),
      helpfulnessTotalNo: _nullableInt(
        json['HelpfulnessTotalNo'] ??
            json['helpfulnessTotalNo'] ??
            json['HelpfulNoTotal'] ??
            json['helpfulNoTotal'],
      ),
      helpfulnessYes: json['HelpfulnessYes'] ?? json['helpfulnessYes'] as bool?,
      helpfulnessNo: json['HelpfulnessNo'] ?? json['helpfulnessNo'] as bool?,
      additionalReviewTypes: additionalReviewTypes,
    );
  }

  ProductReview copyWith({
    int? id,
    int? productId,
    int? customerId,
    String? customerName,
    String? customerAvatarUrl,
    String? title,
    String? reviewText,
    String? replyText,
    int? rating,
    bool? isApproved,
    DateTime? createdOnUtc,
    String? writtenOnStr,
    int? helpfulnessTotalYes,
    int? helpfulnessTotalNo,
    bool? helpfulnessYes,
    bool? helpfulnessNo,
    List<ReviewTypeRating>? additionalReviewTypes,
  }) {
    return ProductReview(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerAvatarUrl: customerAvatarUrl ?? this.customerAvatarUrl,
      title: title ?? this.title,
      reviewText: reviewText ?? this.reviewText,
      replyText: replyText ?? this.replyText,
      rating: rating ?? this.rating,
      isApproved: isApproved ?? this.isApproved,
      createdOnUtc: createdOnUtc ?? this.createdOnUtc,
      writtenOnStr: writtenOnStr ?? this.writtenOnStr,
      helpfulnessTotalYes: helpfulnessTotalYes ?? this.helpfulnessTotalYes,
      helpfulnessTotalNo: helpfulnessTotalNo ?? this.helpfulnessTotalNo,
      helpfulnessYes: helpfulnessYes ?? this.helpfulnessYes,
      helpfulnessNo: helpfulnessNo ?? this.helpfulnessNo,
      additionalReviewTypes: additionalReviewTypes ?? this.additionalReviewTypes,
    );
  }
}

class ProductReviewsResponse {
  const ProductReviewsResponse({
    required this.productId,
    required this.reviews,
    required this.totalReviews,
    required this.ratingSum,
    required this.averageRating,
    required this.allowCustomerReviews,
    required this.canAddNewReview,
    required this.canCurrentCustomerLeaveReview,
  });

  final int productId;
  final List<ProductReview> reviews;
  final int totalReviews;
  final int ratingSum;
  final double averageRating;
  final bool allowCustomerReviews;
  final bool canAddNewReview;
  final bool canCurrentCustomerLeaveReview;

  factory ProductReviewsResponse.fromResponse(
    dynamic payload, {
    required int fallbackProductId,
  }) {
    if (payload is Map<String, dynamic>) {
      return ProductReviewsResponse.fromJson(
        payload,
        fallbackProductId: fallbackProductId,
      );
    }

    if (payload is List) {
      final reviews = payload
          .whereType<Map<String, dynamic>>()
          .map((json) => ProductReview.fromJson(
                json,
                fallbackProductId: fallbackProductId,
              ))
          .toList();
      final ratingSum = reviews.fold<int>(0, (sum, review) => sum + review.rating);
      final totalReviews = reviews.length;
      final average = totalReviews == 0 ? 0.0 : ratingSum / totalReviews;
      return ProductReviewsResponse(
        productId: fallbackProductId,
        reviews: reviews,
        totalReviews: totalReviews,
        ratingSum: ratingSum,
        averageRating: average,
        allowCustomerReviews: true,
        canAddNewReview: true,
        canCurrentCustomerLeaveReview: true,
      );
    }

    return ProductReviewsResponse(
      productId: fallbackProductId,
      reviews: const [],
      totalReviews: 0,
      ratingSum: 0,
      averageRating: 0.0,
      allowCustomerReviews: true,
      canAddNewReview: true,
      canCurrentCustomerLeaveReview: true,
    );
  }

  factory ProductReviewsResponse.fromJson(
    Map<String, dynamic> json, {
    required int fallbackProductId,
  }) {
    int _int(dynamic value) =>
        value is int ? value : (value is num ? value.toInt() : int.tryParse('$value') ?? 0);

    double _double(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse('$value') ?? 0.0;
    }

    bool _bool(dynamic value) =>
        value is bool ? value : (value is num ? value != 0 : '$value'.toLowerCase() == 'true');

    // Check for nested ProductReviewOverview or ProductReviews structures
    Map<String, dynamic>? reviewOverview;
    Map<String, dynamic>? productReviews;
    Map<String, dynamic>? addProductReview;
    
    if (json['ProductReviewOverview'] is Map<String, dynamic>) {
      reviewOverview = json['ProductReviewOverview'] as Map<String, dynamic>;
    } else if (json['productReviewOverview'] is Map<String, dynamic>) {
      reviewOverview = json['productReviewOverview'] as Map<String, dynamic>;
    }
    
    if (json['ProductReviews'] is Map<String, dynamic>) {
      productReviews = json['ProductReviews'] as Map<String, dynamic>;
      if (productReviews!['AddProductReview'] is Map<String, dynamic>) {
        addProductReview = productReviews!['AddProductReview'] as Map<String, dynamic>;
      } else if (productReviews!['addProductReview'] is Map<String, dynamic>) {
        addProductReview = productReviews!['addProductReview'] as Map<String, dynamic>;
      }
    } else if (json['productReviews'] is Map<String, dynamic>) {
      productReviews = json['productReviews'] as Map<String, dynamic>;
      if (productReviews!['AddProductReview'] is Map<String, dynamic>) {
        addProductReview = productReviews!['AddProductReview'] as Map<String, dynamic>;
      } else if (productReviews!['addProductReview'] is Map<String, dynamic>) {
        addProductReview = productReviews!['addProductReview'] as Map<String, dynamic>;
      }
    }

    // Use nested data if available, otherwise use root level
    final effectiveJson = reviewOverview ?? productReviews ?? json;

    final reviewsRaw = json['Reviews'] ??
        json['reviews'] ??
        productReviews?['Items'] ??
        productReviews?['items'] ??
        json['Items'] ??
        json['items'] ??
        json['data'];

    final reviews = reviewsRaw is List
        ? reviewsRaw
            .whereType<Map<String, dynamic>>()
            .map((review) => ProductReview.fromJson(
                  review,
                  fallbackProductId: _int(json['ProductId'] ?? json['productId'] ?? fallbackProductId),
                ))
            .toList()
        : const <ProductReview>[];

    final productId = _int(json['ProductId'] ?? json['productId'] ?? effectiveJson['ProductId'] ?? effectiveJson['productId'] ?? fallbackProductId);
    final rawRatingSum = _int(effectiveJson['RatingSum'] ?? effectiveJson['ratingSum'] ?? json['RatingSum'] ?? json['ratingSum']);
    final rawTotalReviews = _int(
      effectiveJson['TotalReviews'] ?? effectiveJson['totalReviews'] ?? json['TotalReviews'] ?? json['totalReviews'] ?? reviews.length,
    );
    final totalReviews =
        rawTotalReviews == 0 && reviews.isNotEmpty ? reviews.length : rawTotalReviews;
    final ratingSum = rawRatingSum == 0 && reviews.isNotEmpty
        ? reviews.fold<int>(0, (sum, review) => sum + review.rating)
        : rawRatingSum;
    final rawAverage = _double(effectiveJson['AverageRating'] ?? effectiveJson['averageRating'] ?? json['AverageRating'] ?? json['averageRating']);
    final averageRating = rawAverage == 0.0 && totalReviews > 0
        ? ratingSum / totalReviews
        : rawAverage;
    
    // Check AddProductReview first, then ProductReviewOverview, then root
    final allowCustomerReviews = _bool(
      addProductReview?['AllowCustomerReviews'] ??
          addProductReview?['allowCustomerReviews'] ??
          effectiveJson['AllowCustomerReviews'] ??
          effectiveJson['allowCustomerReviews'] ??
          json['AllowCustomerReviews'] ??
          json['allowCustomerReviews'] ??
          true,
    );
    final canAddNewReview = _bool(
      addProductReview?['CanAddNewReview'] ??
          addProductReview?['canAddNewReview'] ??
          effectiveJson['CanAddNewReview'] ??
          effectiveJson['canAddNewReview'] ??
          json['CanAddNewReview'] ??
          json['canAddNewReview'] ??
          true,
    );
    final canCurrentCustomerLeaveReview = _bool(
      addProductReview?['CanCurrentCustomerLeaveReview'] ??
          addProductReview?['canCurrentCustomerLeaveReview'] ??
          effectiveJson['CanCurrentCustomerLeaveReview'] ??
          effectiveJson['canCurrentCustomerLeaveReview'] ??
          json['CanCurrentCustomerLeaveReview'] ??
          json['canCurrentCustomerLeaveReview'] ??
          true,
    );

    return ProductReviewsResponse(
      productId: productId,
      reviews: reviews,
      totalReviews: totalReviews,
      ratingSum: ratingSum,
      averageRating: averageRating,
      allowCustomerReviews: allowCustomerReviews,
      canAddNewReview: canAddNewReview,
      canCurrentCustomerLeaveReview: canCurrentCustomerLeaveReview,
    );
  }
}

class ProductReviewSummary {
  const ProductReviewSummary({
    required this.totalReviews,
    required this.averageRating,
    this.ratingDistribution,
  });

  final int totalReviews;
  final double averageRating;
  final Map<int, int>? ratingDistribution; // rating -> count

  factory ProductReviewSummary.fromJson(Map<String, dynamic> json) {
    final total = (json['TotalReviews'] ?? json['totalReviews'] ?? 0) as int;
    final avg = (json['AverageRating'] ?? json['averageRating'] ?? 0.0) as num;

    Map<int, int>? distribution;
    if (json['RatingDistribution'] != null || json['ratingDistribution'] != null) {
      final dist = json['RatingDistribution'] ?? json['ratingDistribution'];
      if (dist is Map) {
        distribution = dist.map((key, value) => MapEntry(
          int.tryParse('$key') ?? 0,
          int.tryParse('$value') ?? 0,
        ));
      }
    }

    return ProductReviewSummary(
      totalReviews: total,
      averageRating: avg.toDouble(),
      ratingDistribution: distribution,
    );
  }
}

class AddProductReviewRequest {
  const AddProductReviewRequest({
    required this.productId,
    required this.rating,
    required this.reviewText,
    this.title,
    this.additionalReviewTypes,
  });

  final int productId;
  final int rating; // 1-5
  final String reviewText;
  final String? title;
  final List<ReviewTypeRating>? additionalReviewTypes;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'productId': productId,
      'reviewText': reviewText,
      'rating': rating,
    };
    if (title != null && title!.isNotEmpty) {
      data['title'] = title;
    }
    if (additionalReviewTypes != null && additionalReviewTypes!.isNotEmpty) {
      data['additionalReviewTypes'] =
          additionalReviewTypes!.map((type) => type.toRequestJson()).toList();
    }
    return data;
  }
}

class ReviewHelpfulnessResponse {
  const ReviewHelpfulnessResponse({
    required this.success,
    this.result,
    this.totalYes,
    this.totalNo,
  });

  final bool success;
  final String? result;
  final int? totalYes;
  final int? totalNo;

  factory ReviewHelpfulnessResponse.fromJson(
    Map<String, dynamic> json, {
    required bool fallbackSuccess,
  }) {
    int? _nullableInt(dynamic value) {
      if (value == null) return null;
      return value is int
          ? value
          : (value is num ? value.toInt() : int.tryParse('$value'));
    }

    bool _bool(dynamic value) =>
        value is bool ? value : (value is num ? value != 0 : '$value'.toLowerCase() == 'true');

    final rawResult = json['Result'] ?? json['result'];
    final result = rawResult?.toString();
    final totalYes = _nullableInt(json['TotalYes'] ?? json['totalYes']);
    final totalNo = _nullableInt(json['TotalNo'] ?? json['totalNo']);
    final successValue = json['Success'] ?? json['success'];
    final success = successValue == null
        ? (result == null
            ? fallbackSuccess
            : result.toLowerCase() == 'success' || result.toLowerCase() == 'ok')
        : _bool(successValue);

    return ReviewHelpfulnessResponse(
      success: success,
      result: result,
      totalYes: totalYes,
      totalNo: totalNo,
    );
  }
}

class SetReviewHelpfulnessRequest {
  const SetReviewHelpfulnessRequest({
    required this.productReviewId,
    required this.wasHelpful,
  });

  final int productReviewId;
  final bool wasHelpful; // true = helpful, false = not helpful

  Map<String, dynamic> toJson() {
    return {
      'productReviewId': productReviewId,
      'wasHelpful': wasHelpful,
    };
  }
}
