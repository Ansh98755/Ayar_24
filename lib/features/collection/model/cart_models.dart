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
  final bool allowItemEditing;
  final List<String> warnings;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    double _double(dynamic value) =>
        value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    int _int(dynamic value) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? 0;

    return CartItemModel(
      id: _int(json['Id']),
      productId: _int(json['ProductId']),
      productName: json['ProductName'] as String? ?? '',
      productSeName: json['ProductSeName'] as String?,
      sku: json['Sku'] as String?,
      pictureUrl: json['PictureUrl'] as String?,
      unitPrice: json['UnitPrice'] as String?,
      unitPriceValue: _double(json['UnitPriceValue']),
      subTotal: json['SubTotal'] as String?,
      subTotalValue: _double(json['SubTotalValue']),
      quantity: _int(json['Quantity']),
      attributeInfo: json['AttributeInfo'] as String?,
      allowItemEditing: json['AllowItemEditing'] as bool? ?? false,
      warnings:
          (json['Warnings'] as List?)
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
        (json['Items'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(CartItemModel.fromJson)
            .toList(growable: false) ??
        const <CartItemModel>[];

    return CartDto(
      items: items,
      subTotal: json['SubTotal'] as String? ?? '',
      subTotalValue: _double(json['SubTotalValue']),
      orderTotal: json['OrderTotal'] as String? ?? '',
      orderTotalValue: _double(json['OrderTotalValue']),
      totalProducts: _int(json['TotalProducts']),
      isEditable: json['IsEditable'] as bool? ?? false,
      warnings:
          (json['Warnings'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[],
      minOrderSubtotalWarning: json['MinOrderSubtotalWarning'] as String?,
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
        (json['Items'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(CartItemModel.fromJson)
            .toList(growable: false) ??
        const <CartItemModel>[];

    return CartSummaryDto(
      items: items,
      totalProducts: _int(json['TotalProducts']),
      subTotal: json['SubTotal'] as String?,
      subTotalValue: _double(json['SubTotalValue']),
      displayShoppingCartButton:
          json['DisplayShoppingCartButton'] as bool? ?? false,
      displayCheckoutButton: json['DisplayCheckoutButton'] as bool? ?? false,
    );
  }
}
