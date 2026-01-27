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
    Map<String, dynamic>? _map(dynamic value) =>
        value is Map<String, dynamic> ? value : null;

    final picture =
        _map(json['PictureModel']) ??
        _map(json['pictureModel']) ??
        _map(json['Picture']) ??
        _map(json['picture']);
    final imageUrl =
        picture?['ImageUrl'] as String? ??
        picture?['imageUrl'] as String? ??
        picture?['FullSizeImageUrl'] as String? ??
        picture?['fullSizeImageUrl'] as String? ??
        '';
    final rawId = json['Id'] ?? json['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    return CategorySummary(
      id: id,
      name: json['Name'] as String? ?? json['name'] as String? ?? '',
      thumbnailUrl: imageUrl,
    );
  }
}

class ProductSpecificationAttribute {
  const ProductSpecificationAttribute({
    required this.id,
    required this.name,
    required this.value,
    this.colorSquaresRgb,
  });

  final int id;
  final String name;
  final String value;
  final String? colorSquaresRgb;

  factory ProductSpecificationAttribute.fromJson(Map<String, dynamic> json) {
    int _int(dynamic value) =>
        value is int ? value : int.tryParse('$value') ?? 0;

    return ProductSpecificationAttribute(
      id: _int(
        json['SpecificationAttributeId'] ?? json['specificationAttributeId'],
      ),
      name:
          json['SpecificationAttributeName'] as String? ??
          json['specificationAttributeName'] as String? ??
          '',
      value: json['ValueRaw'] as String? ?? json['valueRaw'] as String? ?? '',
      colorSquaresRgb:
          json['ColorSquaresRgb'] as String? ??
          json['colorSquaresRgb'] as String?,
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
    this.fullDescription,
    this.seName,
    this.sku,
    this.categoryName,
    this.productType,
    this.priceLabel,
    this.productWeight,
    this.purityType,
    this.specifications = const <ProductSpecificationAttribute>[],
    this.pictureUrls = const <String>[],
  });

  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final String? shortDescription;
  final String? fullDescription;
  final String? seName;
  final String? sku;
  final String? categoryName;
  final String? productType;
  final String? priceLabel;
  /// Weight from API (ProductPrice.ProductWeight) when present.
  final String? productWeight;
  /// Purity from API (PurityType) when present.
  final String? purityType;
  final List<ProductSpecificationAttribute> specifications;
  final List<String> pictureUrls; // Multiple images from API

  String? _specValueFor(List<String> tokens) {
    if (specifications.isEmpty) return null;
    for (final attribute in specifications) {
      final name = attribute.name.toLowerCase();
      if (tokens.any(name.contains)) {
        final value = attribute.value.trim();
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }

  /// Weight from API: specification attributes first, then ProductPrice.ProductWeight.
  String? get weightLabel =>
      _specValueFor(const ['weight', 'wt', 'gram', 'gm', 'gms']) ??
      (productWeight != null && productWeight!.trim().isNotEmpty
          ? productWeight
          : null);

  /// Karat/purity from specification attributes.
  String? get karatLabel =>
      _specValueFor(const ['karat', 'carat', 'kt', 'purity']);

  /// Purity display: specification karat/purity first, then API PurityType.
  String? get purityDisplay =>
      (karatLabel != null && karatLabel!.trim().isNotEmpty ? karatLabel : null) ??
      (purityType != null && purityType!.trim().isNotEmpty ? purityType : null);

  factory CategoryProduct.fromJson(Map<String, dynamic> json) {
    final picture =
        json['Picture'] as Map<String, dynamic>? ??
        json['picture'] as Map<String, dynamic>? ??
        json['PictureModel'] as Map<String, dynamic>? ??
        json['pictureModel'] as Map<String, dynamic>? ??
        json['DefaultPictureModel'] as Map<String, dynamic>? ??
        json['defaultPictureModel'] as Map<String, dynamic>? ??
        const <String, dynamic>{};

    final productPrice =
        json['ProductPrice'] as Map<String, dynamic>? ??
        json['productPrice'] as Map<String, dynamic>? ??
        const <String, dynamic>{};

    final rawId =
        json['Id'] ?? json['id'] ?? json['ProductId'] ?? json['productId'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    final priceValue =
        (productPrice['PriceValue'] ?? productPrice['priceValue']) as num? ?? 0;
    final priceLabel =
        productPrice['Price'] as String? ?? productPrice['price'] as String?;
    final productWeight =
        productPrice['ProductWeight'] as String? ??
        productPrice['productWeight'] as String?;
    final purityType =
        json['PurityType'] as String? ?? json['purityType'] as String?;

    final specModel =
        json['ProductSpecification'] as Map<String, dynamic>? ??
        json['productSpecification'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final specAttributes =
        (specModel['Attributes'] ?? specModel['attributes']) as List?;
    final specifications =
        specAttributes
            ?.whereType<Map<String, dynamic>>()
            .map(ProductSpecificationAttribute.fromJson)
            .toList(growable: false) ??
        const <ProductSpecificationAttribute>[];

    double parsedPrice = priceValue.toDouble();
    if (parsedPrice == 0 && priceLabel != null && priceLabel.isNotEmpty) {
      final cleaned = priceLabel.replaceAll(RegExp(r'[^0-9.]'), '');
      parsedPrice = double.tryParse(cleaned) ?? parsedPrice;
    }

    // Parse multiple pictures if available
    final picturesData = json['Pictures'] ?? json['pictures'] ?? json['PictureModels'] ?? json['pictureModels'];
    final List<String> pictureUrls = [];
    
    if (picturesData is List) {
      // Multiple pictures array
      for (final pic in picturesData) {
        if (pic is Map<String, dynamic>) {
          final url = pic['ImageUrl'] as String? ??
              pic['imageUrl'] as String? ??
              pic['FullSizeImageUrl'] as String? ??
              pic['fullSizeImageUrl'] as String?;
          if (url != null && url.isNotEmpty) {
            pictureUrls.add(url);
          }
        }
      }
    }
    
    // If no pictures array, use single picture
    final singleImageUrl = picture['ImageUrl'] as String? ??
        picture['imageUrl'] as String? ??
        picture['FullSizeImageUrl'] as String? ??
        picture['fullSizeImageUrl'] as String? ??
        '';
    
    // If we have multiple pictures, use them; otherwise use single image
    final finalPictureUrls = pictureUrls.isNotEmpty 
        ? pictureUrls 
        : (singleImageUrl.isNotEmpty ? [singleImageUrl] : <String>[]);

    return CategoryProduct(
      id: id,
      name: json['Name'] as String? ?? json['name'] as String? ?? '',
      price: parsedPrice,
      imageUrl: singleImageUrl,
      shortDescription:
          json['ShortDescription'] as String? ??
          json['shortDescription'] as String?,
      fullDescription:
          json['FullDescription'] as String? ??
          json['fullDescription'] as String?,
      seName: json['SeName'] as String? ?? json['seName'] as String?,
      sku: json['Sku'] as String? ?? json['sku'] as String?,
      categoryName:
          json['CategoryName'] as String? ?? json['categoryName'] as String?,
      productType:
          json['ProductType'] as String? ?? json['productType'] as String?,
      priceLabel: priceLabel,
      productWeight: productWeight,
      purityType: purityType,
      specifications: specifications,
      pictureUrls: finalPictureUrls,
    );
  }
}
