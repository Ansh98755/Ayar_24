class CategorySummary {
  const CategorySummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
  });

  final int id;
  final String name;
  final String thumbnailUrl;

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    final picture = json['PictureModel'] as Map<String, dynamic>?;
    final imageUrl = picture?['ImageUrl'] as String? ?? '';
    final rawId = json['Id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    return CategorySummary(
      id: id,
      name: json['Name'] as String? ?? '',
      thumbnailUrl: imageUrl,
    );
  }
}

class CategoryProduct {
  const CategoryProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.shortDescription,
  });

  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final String? shortDescription;

  factory CategoryProduct.fromJson(Map<String, dynamic> json) {
    final picture =
        json['Picture'] as Map<String, dynamic>? ??
        json['PictureModel'] as Map<String, dynamic>? ??
        json['DefaultPictureModel'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final productPrice =
        json['ProductPrice'] as Map<String, dynamic>? ??
        const <String, dynamic>{};

    final rawId = json['Id'] ?? json['ProductId'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    final priceValue = productPrice['PriceValue'] as num? ?? 0;

    return CategoryProduct(
      id: id,
      name: json['Name'] as String? ?? '',
      price: priceValue.toDouble(),
      imageUrl: picture['ImageUrl'] as String? ?? '',
      shortDescription: json['ShortDescription'] as String?,
    );
  }
}
