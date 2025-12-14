class ProductReview {
  const ProductReview({
    required this.id,
    required this.productId,
    required this.customerId,
    this.customerName,
    this.reviewText,
    required this.rating,
    required this.isApproved,
    required this.createdOnUtc,
    this.helpfulnessTotalYes,
    this.helpfulnessTotalNo,
    this.helpfulnessYes,
    this.helpfulnessNo,
  });

  final int id;
  final int productId;
  final int customerId;
  final String? customerName;
  final String? reviewText;
  final int rating; // Typically 1-5
  final bool isApproved;
  final DateTime createdOnUtc;
  final int? helpfulnessTotalYes;
  final int? helpfulnessTotalNo;
  final bool? helpfulnessYes; // User's vote (true = helpful, false = not helpful, null = no vote)
  final bool? helpfulnessNo;

  String get displayName => customerName ?? 'Anonymous Customer';
  
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdOnUtc);
    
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

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    int _int(dynamic value) =>
        value is int ? value : (value is num ? value.toInt() : int.tryParse('$value') ?? 0);
    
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

    return ProductReview(
      id: _int(json['Id'] ?? json['id']),
      productId: _int(json['ProductId'] ?? json['productId']),
      customerId: _int(json['CustomerId'] ?? json['customerId']),
      customerName: json['CustomerName'] ?? json['customerName'] as String?,
      reviewText: json['ReviewText'] ?? json['reviewText'] ?? json['Review'] ?? json['review'] as String?,
      rating: _int(json['Rating'] ?? json['rating']),
      isApproved: _bool(json['IsApproved'] ?? json['isApproved'] ?? true),
      createdOnUtc: _dateTime(json['CreatedOnUtc'] ?? json['createdOnUtc'] ?? json['CreatedOn'] ?? json['createdOn']) ?? DateTime.now(),
      helpfulnessTotalYes: json['HelpfulnessTotalYes'] ?? json['helpfulnessTotalYes'] as int?,
      helpfulnessTotalNo: json['HelpfulnessTotalNo'] ?? json['helpfulnessTotalNo'] as int?,
      helpfulnessYes: json['HelpfulnessYes'] ?? json['helpfulnessYes'] as bool?,
      helpfulnessNo: json['HelpfulnessNo'] ?? json['helpfulnessNo'] as bool?,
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
  });

  final int productId;
  final int rating; // 1-5
  final String reviewText;
  final String? title;

  Map<String, dynamic> toJson() {
    return {
      'ProductId': productId,
      'Rating': rating,
      'ReviewText': reviewText,
      if (title != null && title!.isNotEmpty) 'Title': title,
    };
  }
}

class SetReviewHelpfulnessRequest {
  const SetReviewHelpfulnessRequest({
    required this.reviewId,
    required this.wasHelpful,
  });

  final int reviewId;
  final bool wasHelpful; // true = helpful, false = not helpful

  Map<String, dynamic> toJson() {
    return {
      'ReviewId': reviewId,
      'WasHelpful': wasHelpful,
    };
  }
}

