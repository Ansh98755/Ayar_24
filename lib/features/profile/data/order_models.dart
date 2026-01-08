import 'package:flutter/material.dart';
import 'package:ayar_app/theme/ayar_theme.dart';

// Helper functions for parsing
double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

String? _string(dynamic value) => value?.toString();


// Order Item DTO
class OrderItemDto {
  const OrderItemDto({
    required this.id,
    required this.productId,
    required this.productName,
    this.productSeName,
    this.sku,
    this.pictureUrl,
    required this.unitPrice,
    required this.unitPriceValue,
    required this.subTotal,
    required this.subTotalValue,
    required this.quantity,
    this.attributeInfo,
    this.weight,
    this.weightValue,
  });

  final int id;
  final int productId;
  final String productName;
  final String? productSeName;
  final String? sku;
  final String? pictureUrl;
  final String unitPrice;
  final double unitPriceValue;
  final String subTotal;
  final double subTotalValue;
  final int quantity;
  final String? attributeInfo;
  final String? weight;
  final double? weightValue;

  factory OrderItemDto.fromJson(Map<String, dynamic> json) {
    return OrderItemDto(
      id: _int(json['Id'] ?? json['id']),
      productId: _int(json['ProductId'] ?? json['productId']),
      productName: _string(json['ProductName'] ?? json['productName']) ?? '',
      productSeName: _string(json['ProductSeName'] ?? json['productSeName']),
      sku: _string(json['Sku'] ?? json['sku']),
      pictureUrl: _string(json['PictureUrl'] ?? json['pictureUrl']),
      unitPrice: _string(json['UnitPrice'] ?? json['unitPrice']) ?? '',
      unitPriceValue: _double(json['UnitPriceValue'] ?? json['unitPriceValue']),
      subTotal: _string(json['SubTotal'] ?? json['subTotal']) ?? '',
      subTotalValue: _double(json['SubTotalValue'] ?? json['subTotalValue']),
      quantity: _int(json['Quantity'] ?? json['quantity']),
      attributeInfo: _string(json['AttributeInfo'] ?? json['attributeInfo']),
      weight: _string(json['Weight'] ?? json['weight']),
      weightValue: json['WeightValue'] != null
          ? _double(json['WeightValue'] ?? json['weightValue'])
          : null,
    );
  }
}

// Order DTO (for list of orders)
class OrderDto {
  const OrderDto({
    required this.id,
    required this.orderNumber,
    required this.orderStatus,
    this.orderStatusId,
    required this.orderTotal,
    required this.orderTotalValue,
    required this.createdOn,
    this.fulfillmentType,
    this.fulfillmentTypeId,
    this.pickupStore,
    this.pickupStoreId,
    this.delegateName,
    this.customerName,
    this.customerPhone,
    this.customerAddress,
    this.items,
  });

  final int id;
  final String orderNumber;
  final String orderStatus;
  final int? orderStatusId;
  final String orderTotal;
  final double orderTotalValue;
  final DateTime createdOn;
  final String? fulfillmentType;
  final int? fulfillmentTypeId;
  final String? pickupStore;
  final int? pickupStoreId;
  final String? delegateName;
  final String? customerName;
  final String? customerPhone;
  final String? customerAddress;
  final List<OrderItemDto>? items;

  factory OrderDto.fromJson(Map<String, dynamic> json) {
    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }
      return null;
    }

    final itemsData = json['Items'] ?? json['items'];
    List<OrderItemDto>? items;
    if (itemsData is List) {
      items = itemsData
          .whereType<Map<String, dynamic>>()
          .map((item) => OrderItemDto.fromJson(item))
          .toList();
    }

    return OrderDto(
      id: _int(json['Id'] ?? json['id']),
      orderNumber: _string(json['OrderNumber'] ?? json['orderNumber']) ?? '',
      orderStatus: _string(json['OrderStatus'] ?? json['orderStatus']) ?? '',
      orderStatusId: json['OrderStatusId'] != null || json['orderStatusId'] != null
          ? _int(json['OrderStatusId'] ?? json['orderStatusId'])
          : null,
      orderTotal: _string(json['OrderTotal'] ?? json['orderTotal']) ?? '',
      orderTotalValue: _double(json['OrderTotalValue'] ?? json['orderTotalValue']),
      createdOn: parseDateTime(json['CreatedOn'] ?? json['createdOn']) ?? DateTime.now(),
      fulfillmentType: _string(json['FulfillmentType'] ?? json['fulfillmentType']),
      fulfillmentTypeId: json['FulfillmentTypeId'] != null || json['fulfillmentTypeId'] != null
          ? _int(json['FulfillmentTypeId'] ?? json['fulfillmentTypeId'])
          : null,
      pickupStore: _string(json['PickupStore'] ?? json['pickupStore']),
      pickupStoreId: json['PickupStoreId'] != null || json['pickupStoreId'] != null
          ? _int(json['PickupStoreId'] ?? json['pickupStoreId'])
          : null,
      delegateName: _string(json['DelegateName'] ?? json['delegateName']),
      customerName: _string(json['CustomerName'] ?? json['customerName']),
      customerPhone: _string(json['CustomerPhone'] ?? json['customerPhone']),
      customerAddress: _string(json['CustomerAddress'] ?? json['customerAddress']),
      items: items,
    );
  }

  // Helper method to get status color
  Color get statusColor {
    final status = orderStatus.toLowerCase();
    if (status.contains('delivered') || status.contains('completed')) {
      return AyarTheme.success;
    } else if (status.contains('pending') || status.contains('processing')) {
      return AyarTheme.warning;
    } else if (status.contains('cancelled') || status.contains('failed')) {
      return Colors.red;
    }
    return AyarTheme.warning;
  }
}

// Order Details DTO (for individual order details)
class OrderDetailsDto {
  const OrderDetailsDto({
    required this.id,
    required this.orderNumber,
    required this.orderStatus,
    this.orderStatusId,
    required this.orderTotal,
    required this.orderTotalValue,
    required this.subTotal,
    required this.subTotalValue,
    required this.createdOn,
    this.fulfillmentType,
    this.fulfillmentTypeId,
    this.pickupStore,
    this.pickupStoreId,
    this.delegateName,
    this.customerName,
    this.customerPhone,
    this.customerAddress,
    required this.items,
    this.deliveryFee,
    this.deliveryFeeValue,
    this.shippingMethod,
    this.paymentMethod,
    this.paymentStatus,
  });

  final int id;
  final String orderNumber;
  final String orderStatus;
  final int? orderStatusId;
  final String orderTotal;
  final double orderTotalValue;
  final String subTotal;
  final double subTotalValue;
  final DateTime createdOn;
  final String? fulfillmentType;
  final int? fulfillmentTypeId;
  final String? pickupStore;
  final int? pickupStoreId;
  final String? delegateName;
  final String? customerName;
  final String? customerPhone;
  final String? customerAddress;
  final List<OrderItemDto> items;
  final String? deliveryFee;
  final double? deliveryFeeValue;
  final String? shippingMethod;
  final String? paymentMethod;
  final String? paymentStatus;

  factory OrderDetailsDto.fromJson(Map<String, dynamic> json) {
    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }
      return null;
    }

    final itemsData = json['Items'] ?? json['items'] ?? [];
    final items = (itemsData is List
            ? itemsData.whereType<Map<String, dynamic>>().toList()
            : <Map<String, dynamic>>[])
        .map((item) => OrderItemDto.fromJson(item))
        .toList();

    return OrderDetailsDto(
      id: _int(json['Id'] ?? json['id']),
      orderNumber: _string(json['OrderNumber'] ?? json['orderNumber']) ?? '',
      orderStatus: _string(json['OrderStatus'] ?? json['orderStatus']) ?? '',
      orderStatusId: json['OrderStatusId'] != null || json['orderStatusId'] != null
          ? _int(json['OrderStatusId'] ?? json['orderStatusId'])
          : null,
      orderTotal: _string(json['OrderTotal'] ?? json['orderTotal']) ?? '',
      orderTotalValue: _double(json['OrderTotalValue'] ?? json['orderTotalValue']),
      subTotal: _string(json['SubTotal'] ?? json['subTotal']) ?? '',
      subTotalValue: _double(json['SubTotalValue'] ?? json['subTotalValue']),
      createdOn: parseDateTime(json['CreatedOn'] ?? json['createdOn']) ?? DateTime.now(),
      fulfillmentType: _string(json['FulfillmentType'] ?? json['fulfillmentType']),
      fulfillmentTypeId: json['FulfillmentTypeId'] != null || json['fulfillmentTypeId'] != null
          ? _int(json['FulfillmentTypeId'] ?? json['fulfillmentTypeId'])
          : null,
      pickupStore: _string(json['PickupStore'] ?? json['pickupStore']),
      pickupStoreId: json['PickupStoreId'] != null || json['pickupStoreId'] != null
          ? _int(json['PickupStoreId'] ?? json['pickupStoreId'])
          : null,
      delegateName: _string(json['DelegateName'] ?? json['delegateName']),
      customerName: _string(json['CustomerName'] ?? json['customerName']),
      customerPhone: _string(json['CustomerPhone'] ?? json['customerPhone']),
      customerAddress: _string(json['CustomerAddress'] ?? json['customerAddress']),
      items: items,
      deliveryFee: _string(json['DeliveryFee'] ?? json['deliveryFee']),
      deliveryFeeValue: json['DeliveryFeeValue'] != null || json['deliveryFeeValue'] != null
          ? _double(json['DeliveryFeeValue'] ?? json['deliveryFeeValue'])
          : null,
      shippingMethod: _string(json['ShippingMethod'] ?? json['shippingMethod']),
      paymentMethod: _string(json['PaymentMethod'] ?? json['paymentMethod']),
      paymentStatus: _string(json['PaymentStatus'] ?? json['paymentStatus']),
    );
  }

  // Helper method to get status color
  Color get statusColor {
    final status = orderStatus.toLowerCase();
    if (status.contains('delivered') || status.contains('completed')) {
      return AyarTheme.success;
    } else if (status.contains('pending') || status.contains('processing')) {
      return AyarTheme.warning;
    } else if (status.contains('cancelled') || status.contains('failed')) {
      return Colors.red;
    }
    return AyarTheme.warning;
  }
}
