class ProductDetails {
  const ProductDetails({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.fullDescription,
    required this.productPrice,
    required this.pictureModels,
    required this.defaultPictureModel,
    required this.productAttributes,
    required this.sku,
    required this.stockAvailability,
    required this.inStock,
    required this.purityType,
    required this.pickupPoints,
  });

  final int id;
  final String name;
  final String? shortDescription;
  final String? fullDescription;
  final ProductPrice productPrice;
  final List<PictureModel> pictureModels;
  final PictureModel defaultPictureModel;
  final List<ProductAttribute> productAttributes;
  final String? sku;
  final String stockAvailability;
  final bool inStock;
  final String? purityType;
  final List<PickupPoint> pickupPoints;

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        json.containsKey('data') ? json['data'] as Map<String, dynamic> : json;

    final rawId = data['Id'] ?? data['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

    // Parse pictures
    final defaultPictureData =
        data['DefaultPictureModel'] as Map<String, dynamic>? ??
        data['defaultPictureModel'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final defaultPicture = PictureModel.fromJson(defaultPictureData);

    final picturesData = data['PictureModels'] ?? data['pictureModels'];
    final pictureModels = <PictureModel>[];
    if (picturesData is List) {
      for (final pic in picturesData) {
        if (pic is Map<String, dynamic>) {
          pictureModels.add(PictureModel.fromJson(pic));
        }
      }
    }
    // If no PictureModels, use DefaultPictureModel
    if (pictureModels.isEmpty && defaultPicture.imageUrl.isNotEmpty) {
      pictureModels.add(defaultPicture);
    }

    // Parse product price
    final priceData =
        data['ProductPrice'] as Map<String, dynamic>? ??
        data['productPrice'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final productPrice = ProductPrice.fromJson(priceData);

    // Parse product attributes
    final attributesData =
        data['ProductAttributes'] ?? data['productAttributes'];
    final productAttributes = <ProductAttribute>[];
    if (attributesData is List) {
      for (final attr in attributesData) {
        if (attr is Map<String, dynamic>) {
          productAttributes.add(ProductAttribute.fromJson(attr));
        }
      }
    }

    // Stock availability
    final stockAvailability =
        data['StockAvailability'] as String? ??
        data['stockAvailability'] as String? ??
        'In stock';
    final inStock =
        data['InStock'] as bool? ?? data['inStock'] as bool? ?? true;

    // Purity type (for Karat)
    final purityType =
        data['PurityType'] as String? ?? data['purityType'] as String?;

    // Parse pickup points
    final pickupPointsData = data['PickupPoints'] ?? data['pickupPoints'];
    final pickupPoints = <PickupPoint>[];
    if (pickupPointsData is List) {
      for (final point in pickupPointsData) {
        if (point is Map<String, dynamic>) {
          pickupPoints.add(PickupPoint.fromJson(point));
        }
      }
    }

    return ProductDetails(
      id: id,
      name: data['Name'] as String? ?? data['name'] as String? ?? '',
      shortDescription:
          data['ShortDescription'] as String? ??
          data['shortDescription'] as String?,
      fullDescription:
          data['FullDescription'] as String? ??
          data['fullDescription'] as String?,
      productPrice: productPrice,
      pictureModels: pictureModels,
      defaultPictureModel: defaultPicture,
      productAttributes: productAttributes,
      sku: productPrice.sku,
      stockAvailability: stockAvailability,
      inStock: inStock,
      purityType: purityType,
      pickupPoints: pickupPoints,
    );
  }
}

class PickupPoint {
  const PickupPoint({required this.name, this.openingHours, this.fee = 0.0});

  final String name;
  final String? openingHours;
  final double fee;

  factory PickupPoint.fromJson(Map<String, dynamic> json) {
    return PickupPoint(
      name: json['Name'] as String? ?? json['name'] as String? ?? '',
      openingHours:
          json['OpeningHours'] as String? ?? json['openingHours'] as String?,
      fee:
          (json['Fee'] as num?)?.toDouble() ??
          (json['fee'] as num?)?.toDouble() ??
          0.0,
    );
  }
}

class ProductPrice {
  const ProductPrice({
    required this.price,
    required this.priceValue,
    required this.priceLabel,
    required this.sku,
    required this.productWeight,
  });

  final String price;
  final double priceValue;
  final String? priceLabel;
  final String? sku;
  final String? productWeight;

  factory ProductPrice.fromJson(Map<String, dynamic> json) {
    final priceStr =
        json['Price'] as String? ?? json['price'] as String? ?? '0 KWD';
    final priceValue =
        (json['PriceValue'] as num?)?.toDouble() ??
        (json['priceValue'] as num?)?.toDouble() ??
        0.0;

    return ProductPrice(
      price: priceStr,
      priceValue: priceValue,
      priceLabel: json['Price'] as String? ?? json['price'] as String?,
      sku: json['Sku'] as String? ?? json['sku'] as String?,
      productWeight:
          json['ProductWeight'] as String? ?? json['productWeight'] as String?,
    );
  }
}

class PictureModel {
  const PictureModel({
    required this.imageUrl,
    required this.thumbImageUrl,
    required this.fullSizeImageUrl,
    required this.title,
  });

  final String imageUrl;
  final String? thumbImageUrl;
  final String? fullSizeImageUrl;
  final String? title;

  factory PictureModel.fromJson(Map<String, dynamic> json) {
    return PictureModel(
      imageUrl:
          json['ImageUrl'] as String? ??
          json['imageUrl'] as String? ??
          json['FullSizeImageUrl'] as String? ??
          json['fullSizeImageUrl'] as String? ??
          '',
      thumbImageUrl:
          json['ThumbImageUrl'] as String? ?? json['thumbImageUrl'] as String?,
      fullSizeImageUrl:
          json['FullSizeImageUrl'] as String? ??
          json['fullSizeImageUrl'] as String?,
      title: json['Title'] as String? ?? json['title'] as String?,
    );
  }
}

class ProductAttribute {
  const ProductAttribute({
    required this.id,
    required this.name,
    required this.values,
  });

  final int id;
  final String name;
  final List<ProductAttributeValue> values;

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    // Use attribute's Id (e.g. 18) for ProductDetailsAttributeChange API; fallback to ProductAttributeId
    final rawId =
        json['Id'] ??
        json['id'] ??
        json['ProductAttributeId'] ??
        json['productAttributeId'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

    final valuesData = json['Values'] ?? json['values'];
    final values = <ProductAttributeValue>[];
    if (valuesData is List) {
      for (final val in valuesData) {
        if (val is Map<String, dynamic>) {
          values.add(ProductAttributeValue.fromJson(val));
        }
      }
    }

    return ProductAttribute(
      id: id,
      name: json['Name'] as String? ?? json['name'] as String? ?? '',
      values: values,
    );
  }
}

class ProductAttributeValue {
  const ProductAttributeValue({
    required this.id,
    required this.name,
    required this.isPreSelected,
    required this.priceAdjustment,
    required this.priceAdjustmentValue,
  });

  final int id;
  final String name;
  final bool isPreSelected;
  final String? priceAdjustment;
  final double priceAdjustmentValue;

  factory ProductAttributeValue.fromJson(Map<String, dynamic> json) {
    final rawId = json['Id'] ?? json['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

    return ProductAttributeValue(
      id: id,
      name: json['Name'] as String? ?? json['name'] as String? ?? '',
      isPreSelected:
          json['IsPreSelected'] as bool? ??
          json['isPreSelected'] as bool? ??
          false,
      priceAdjustment:
          json['PriceAdjustment'] as String? ??
          json['priceAdjustment'] as String?,
      priceAdjustmentValue:
          (json['PriceAdjustmentValue'] as num?)?.toDouble() ??
          (json['priceAdjustmentValue'] as num?)?.toDouble() ??
          0.0,
    );
  }
}

class ProductAttributeChangeResponse {
  const ProductAttributeChangeResponse({
    required this.productId,
    required this.price,
    required this.sku,
    required this.stockAvailability,
    required this.productWeight,
    this.pictureFullSizeUrl,
    this.pictureDefaultSizeUrl,
    this.pictureIds = const [],
    this.isFreeShipping = false,
    this.message,
  });

  final int productId;
  final String price;
  final String? sku;
  final String stockAvailability;
  final String? productWeight;
  final String? pictureFullSizeUrl;
  final String? pictureDefaultSizeUrl;
  final List<int> pictureIds;
  final bool isFreeShipping;
  final String? message;

  factory ProductAttributeChangeResponse.fromJson(Map<String, dynamic> json) {
    final rawProductId = json['ProductId'] ?? json['productId'];
    final productId =
        rawProductId is int ? rawProductId : int.tryParse('$rawProductId') ?? 0;

    final pictureIdsData = json['pictureIds'] ?? json['PictureIds'] ?? [];
    final pictureIds = <int>[];
    if (pictureIdsData is List) {
      for (final id in pictureIdsData) {
        if (id is int) {
          pictureIds.add(id);
        } else if (id is String) {
          final parsed = int.tryParse(id);
          if (parsed != null) pictureIds.add(parsed);
        }
      }
    }

    // Parse price value from price string (e.g., "271.800 KWD" -> 271.8)
    final priceStr =
        json['price'] as String? ?? json['Price'] as String? ?? '0 KWD';
    final priceValueMatch = RegExp(r'([\d.]+)').firstMatch(priceStr);
    final priceValue =
        priceValueMatch != null
            ? double.tryParse(priceValueMatch.group(1) ?? '0') ?? 0.0
            : 0.0;

    return ProductAttributeChangeResponse(
      productId: productId,
      price: priceStr,
      sku: json['sku'] as String? ?? json['Sku'] as String?,
      stockAvailability:
          json['stockAvailability'] as String? ??
          json['StockAvailability'] as String? ??
          'In stock',
      productWeight:
          json['productWeight'] as String? ?? json['ProductWeight'] as String?,
      pictureFullSizeUrl:
          json['pictureFullSizeUrl'] as String? ??
          json['PictureFullSizeUrl'] as String?,
      pictureDefaultSizeUrl:
          json['pictureDefaultSizeUrl'] as String? ??
          json['PictureDefaultSizeUrl'] as String?,
      pictureIds: pictureIds,
      isFreeShipping:
          json['isFreeShipping'] as bool? ??
          json['IsFreeShipping'] as bool? ??
          false,
      message: json['message'] as String? ?? json['Message'] as String?,
    );
  }
}
