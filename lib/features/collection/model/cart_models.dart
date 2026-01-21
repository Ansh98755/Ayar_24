class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.productSeName,
    this.sku,
    this.pictureUrl,
    this.unitPrice,
    required this.unitPriceValue,
    this.subTotal,
    required this.subTotalValue,
    required this.quantity,
    this.attributeInfo,
    this.weight,
    required this.allowItemEditing,
    required this.warnings,
  });

  final int id;
  final int productId;
  final String productName;
  final String? productSeName;
  final String? sku;
  final String? pictureUrl;
  final String? unitPrice;
  final double unitPriceValue;
  final String? subTotal;
  final double subTotalValue;
  final int quantity;
  final String? attributeInfo;
  final String? weight;
  final bool allowItemEditing;
  final List<String> warnings;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    double _double(dynamic value) =>
        value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    int _int(dynamic value) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? 0;

    return CartItemModel(
      id: _int(json['Id'] ?? json['id']),
      productId: _int(json['ProductId'] ?? json['productId']),
      productName:
          json['ProductName'] as String? ??
          json['productName'] as String? ??
          '',
      productSeName:
          json['ProductSeName'] as String? ??
          json['productSeName'] as String?,
      sku: json['Sku'] as String? ?? json['sku'] as String?,
      pictureUrl:
          json['PictureUrl'] as String? ?? json['pictureUrl'] as String?,
      unitPrice: json['UnitPrice'] as String? ?? json['unitPrice'] as String?,
      unitPriceValue:
          _double(json['UnitPriceValue'] ?? json['unitPriceValue']),
      subTotal: json['SubTotal'] as String? ?? json['subTotal'] as String?,
      subTotalValue: _double(json['SubTotalValue'] ?? json['subTotalValue']),
      quantity: _int(json['Quantity'] ?? json['quantity']),
      attributeInfo:
          json['AttributeInfo'] as String? ?? json['attributeInfo'] as String?,
      weight: json['Weight'] as String? ?? json['weight'] as String?,
      allowItemEditing:
          json['AllowItemEditing'] as bool? ??
          json['allowItemEditing'] as bool? ??
          false,
      warnings:
          (json['Warnings'] as List? ?? json['warnings'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[],
    );
  }
}

class CartDto {
  const CartDto({
    required this.items,
    required this.subTotal,
    required this.subTotalValue,
    required this.orderTotal,
    required this.orderTotalValue,
    required this.totalProducts,
    required this.isEditable,
    required this.warnings,
    this.minOrderSubtotalWarning,
  });

  final List<CartItemModel> items;
  final String subTotal;
  final double subTotalValue;
  final String orderTotal;
  final double orderTotalValue;
  final int totalProducts;
  final bool isEditable;
  final List<String> warnings;
  final String? minOrderSubtotalWarning;

  static const empty = CartDto(
    items: <CartItemModel>[],
    subTotal: '',
    subTotalValue: 0,
    orderTotal: '',
    orderTotalValue: 0,
    totalProducts: 0,
    isEditable: false,
    warnings: <String>[],
  );

  factory CartDto.fromJson(Map<String, dynamic> json) {
    double _double(dynamic value) =>
        value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    int _int(dynamic value) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? 0;

    final items =
        (json['Items'] as List? ?? json['items'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(CartItemModel.fromJson)
            .toList(growable: false) ??
        const <CartItemModel>[];

    return CartDto(
      items: items,
      subTotal:
          json['SubTotal'] as String? ?? json['subTotal'] as String? ?? '',
      subTotalValue: _double(json['SubTotalValue'] ?? json['subTotalValue']),
      orderTotal:
          json['OrderTotal'] as String? ?? json['orderTotal'] as String? ?? '',
      orderTotalValue:
          _double(json['OrderTotalValue'] ?? json['orderTotalValue']),
      totalProducts: _int(json['TotalProducts'] ?? json['totalProducts']),
      isEditable:
          json['IsEditable'] as bool? ??
          json['isEditable'] as bool? ??
          false,
      warnings:
          (json['Warnings'] as List? ?? json['warnings'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[],
      minOrderSubtotalWarning:
          json['MinOrderSubtotalWarning'] as String? ??
          json['minOrderSubtotalWarning'] as String?,
    );
  }
}

class CartSummaryDto {
  const CartSummaryDto({
    required this.items,
    required this.totalProducts,
    required this.subTotal,
    required this.subTotalValue,
    required this.displayShoppingCartButton,
    required this.displayCheckoutButton,
  });

  final List<CartItemModel> items;
  final int totalProducts;
  final String? subTotal;
  final double subTotalValue;
  final bool displayShoppingCartButton;
  final bool displayCheckoutButton;

  static const empty = CartSummaryDto(
    items: <CartItemModel>[],
    totalProducts: 0,
    subTotal: '',
    subTotalValue: 0,
    displayShoppingCartButton: false,
    displayCheckoutButton: false,
  );

  factory CartSummaryDto.fromJson(Map<String, dynamic> json) {
    double _double(dynamic value) =>
        value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    int _int(dynamic value) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? 0;

    final items =
        (json['Items'] as List? ?? json['items'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(CartItemModel.fromJson)
            .toList(growable: false) ??
        const <CartItemModel>[];

    return CartSummaryDto(
      items: items,
      totalProducts: _int(json['TotalProducts'] ?? json['totalProducts']),
      subTotal: json['SubTotal'] as String? ?? json['subTotal'] as String?,
      subTotalValue: _double(json['SubTotalValue'] ?? json['subTotalValue']),
      displayShoppingCartButton:
          json['DisplayShoppingCartButton'] as bool? ??
          json['displayShoppingCartButton'] as bool? ??
          false,
      displayCheckoutButton:
          json['DisplayCheckoutButton'] as bool? ??
          json['displayCheckoutButton'] as bool? ??
          false,
    );
  }
}
