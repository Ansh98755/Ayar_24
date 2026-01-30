import 'package:flutter/material.dart';
import 'package:ayar_app/theme/ayar_theme.dart';

// Helper functions for parsing
double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

String? _string(dynamic value) => value?.toString();

bool _isBlank(String? value) => value == null || value.trim().isEmpty;

String? _stripHtml(String? value) {
  if (value == null) return null;
  return value.replaceAll(RegExp(r'<[^>]*>'), '').trim();
}

String? _pictureUrlFrom(dynamic value) {
  if (value is Map) {
    return _string(
      value['ImageUrl'] ??
          value['imageUrl'] ??
          value['ThumbImageUrl'] ??
          value['thumbImageUrl'] ??
          value['FullSizeImageUrl'] ??
          value['fullSizeImageUrl'],
    );
  }
  return null;
}

DateTime _parseDateTimeFlexible(dynamic value) {
  if (value is DateTime) return value;
  if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      final parts = value.trim().split(' ');
      if (parts.length >= 4) {
        final day = int.tryParse(parts[0]) ?? 1;
        final month = _monthIndex(parts[1]);
        final year = int.tryParse(parts[2]) ?? DateTime.now().year;
        final timeParts = parts[3].split(':');
        var hour = timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 0 : 0;
        final minute =
            timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;
        final meridiem = parts.length > 4 ? parts[4].toUpperCase() : null;
        if (meridiem == 'PM' && hour < 12) {
          hour += 12;
        } else if (meridiem == 'AM' && hour == 12) {
          hour = 0;
        }
        return DateTime(year, month, day, hour, minute);
      }
    }
  }
  return DateTime.now();
}

int _monthIndex(String value) {
  switch (value.toLowerCase()) {
    case 'jan':
      return 1;
    case 'feb':
      return 2;
    case 'mar':
      return 3;
    case 'apr':
      return 4;
    case 'may':
      return 5;
    case 'jun':
      return 6;
    case 'jul':
      return 7;
    case 'aug':
      return 8;
    case 'sep':
      return 9;
    case 'oct':
      return 10;
    case 'nov':
      return 11;
    case 'dec':
      return 12;
    default:
      return 1;
  }
}

class OrderAddress {
  const OrderAddress({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.company,
    this.countryName,
    this.stateProvinceName,
    this.city,
    this.address1,
    this.address2,
    this.zipPostalCode,
    this.phoneNumber,
    this.addressLine,
  });

  final int id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? company;
  final String? countryName;
  final String? stateProvinceName;
  final String? city;
  final String? address1;
  final String? address2;
  final String? zipPostalCode;
  final String? phoneNumber;
  final String? addressLine;

  static OrderAddress? maybeFrom(dynamic value) {
    if (value is Map<String, dynamic>) {
      return OrderAddress.fromJson(value);
    }
    if (value is Map) {
      return OrderAddress.fromJson(Map<String, dynamic>.from(value));
    }
    return null;
  }

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      id: _int(json['Id'] ?? json['id']),
      firstName: _string(json['FirstName'] ?? json['firstName']),
      lastName: _string(json['LastName'] ?? json['lastName']),
      email: _string(json['Email'] ?? json['email']),
      company: _string(json['Company'] ?? json['company']),
      countryName: _string(json['CountryName'] ?? json['countryName']),
      stateProvinceName: _string(
        json['StateProvinceName'] ?? json['stateProvinceName'],
      ),
      city: _string(json['City'] ?? json['city']),
      address1: _string(json['Address1'] ?? json['address1']),
      address2: _string(json['Address2'] ?? json['address2']),
      zipPostalCode: _string(json['ZipPostalCode'] ?? json['zipPostalCode']),
      phoneNumber: _string(json['PhoneNumber'] ?? json['phoneNumber']),
      addressLine: _string(json['AddressLine'] ?? json['addressLine']),
    );
  }

  String get fullName {
    final parts = [firstName, lastName].where((v) => !_isBlank(v)).toList();
    return parts.isEmpty ? '' : parts.join(' ');
  }

  String get displayLine {
    if (!_isBlank(addressLine)) return addressLine!.trim();
    final parts =
        [
          countryName,
          stateProvinceName,
          city,
          address1,
          address2,
          zipPostalCode,
        ].where((v) => !_isBlank(v)).toList();
    return parts.join(', ');
  }

  bool get isEmpty =>
      _isBlank(fullName) && _isBlank(displayLine) && _isBlank(phoneNumber);
}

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

  String? get displayWeight {
    if (!_isBlank(weight)) return weight!.trim();
    if (!_isBlank(attributeInfo)) return attributeInfo!.trim();
    return null;
  }

  factory OrderItemDto.fromJson(Map<String, dynamic> json) {
    final picture =
        _string(json['PictureUrl'] ?? json['pictureUrl']) ??
        _pictureUrlFrom(json['Picture'] ?? json['picture']);
    return OrderItemDto(
      id: _int(json['Id'] ?? json['id']),
      productId: _int(json['ProductId'] ?? json['productId']),
      productName: _string(json['ProductName'] ?? json['productName']) ?? '',
      productSeName: _string(json['ProductSeName'] ?? json['productSeName']),
      sku: _string(json['Sku'] ?? json['sku']),
      pictureUrl: picture,
      unitPrice: _string(json['UnitPrice'] ?? json['unitPrice']) ?? '',
      unitPriceValue: _double(json['UnitPriceValue'] ?? json['unitPriceValue']),
      subTotal: _string(json['SubTotal'] ?? json['subTotal']) ?? '',
      subTotalValue: _double(json['SubTotalValue'] ?? json['subTotalValue']),
      quantity: _int(json['Quantity'] ?? json['quantity']),
      attributeInfo: _stripHtml(
        _string(json['AttributeInfo'] ?? json['attributeInfo']),
      ),
      weight: _string(json['Weight'] ?? json['weight']),
      weightValue:
          json['WeightValue'] != null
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
    this.orderStatusEnum,
    required this.orderTotal,
    required this.orderTotalValue,
    required this.createdOn,
    this.customOrderNumber,
    this.paymentStatus,
    this.shippingStatus,
    this.isReturnRequestAllowed,
    this.fulfillmentType,
    this.fulfillmentTypeId,
    this.pickupStore,
    this.pickupStoreId,
    this.delegateName,
    this.deliveryDelegateId,
    this.deliveryDelegateFullName,
    this.deliveryDelegatePhone,
    this.customerName,
    this.customerPhone,
    this.customerAddress,
    this.items,
  });

  final int id;
  final String orderNumber;
  final String orderStatus;
  final int? orderStatusId;
  final int? orderStatusEnum;
  final String orderTotal;
  final double orderTotalValue;
  final DateTime createdOn;
  final String? customOrderNumber;
  final String? paymentStatus;
  final String? shippingStatus;
  final bool? isReturnRequestAllowed;
  final String? fulfillmentType;
  final int? fulfillmentTypeId;
  final String? pickupStore;
  final int? pickupStoreId;
  final String? delegateName;
  final int? deliveryDelegateId;
  final String? deliveryDelegateFullName;
  final String? deliveryDelegatePhone;
  final String? customerName;
  final String? customerPhone;
  final String? customerAddress;
  final List<OrderItemDto>? items;

  factory OrderDto.fromJson(Map<String, dynamic> json) {
    final itemsData = json['Items'] ?? json['items'];
    List<OrderItemDto>? items;
    if (itemsData is List) {
      items =
          itemsData
              .whereType<Map<String, dynamic>>()
              .map((item) => OrderItemDto.fromJson(item))
              .toList();
    }

    return OrderDto(
      id: _int(json['Id'] ?? json['id']),
      orderNumber:
          _string(
            json['CustomOrderNumber'] ??
                json['customOrderNumber'] ??
                json['OrderNumber'] ??
                json['orderNumber'],
          ) ??
          '',
      orderStatus: _string(json['OrderStatus'] ?? json['orderStatus']) ?? '',
      orderStatusId:
          json['OrderStatusId'] != null || json['orderStatusId'] != null
              ? _int(json['OrderStatusId'] ?? json['orderStatusId'])
              : null,
      orderStatusEnum:
          json['OrderStatusEnum'] != null || json['orderStatusEnum'] != null
              ? _int(json['OrderStatusEnum'] ?? json['orderStatusEnum'])
              : null,
      orderTotal: _string(json['OrderTotal'] ?? json['orderTotal']) ?? '',
      orderTotalValue: _double(
        json['OrderTotalValue'] ?? json['orderTotalValue'],
      ),
      createdOn: _parseDateTimeFlexible(json['CreatedOn'] ?? json['createdOn']),
      customOrderNumber: _string(
        json['CustomOrderNumber'] ?? json['customOrderNumber'],
      ),
      paymentStatus: _string(json['PaymentStatus'] ?? json['paymentStatus']),
      shippingStatus: _string(json['ShippingStatus'] ?? json['shippingStatus']),
      isReturnRequestAllowed:
          json['IsReturnRequestAllowed'] ?? json['isReturnRequestAllowed'],
      fulfillmentType: _string(
        json['FulfillmentType'] ?? json['fulfillmentType'],
      ),
      fulfillmentTypeId:
          json['FulfillmentTypeId'] != null || json['fulfillmentTypeId'] != null
              ? _int(json['FulfillmentTypeId'] ?? json['fulfillmentTypeId'])
              : null,
      pickupStore: _string(json['PickupStore'] ?? json['pickupStore']),
      pickupStoreId:
          json['PickupStoreId'] != null || json['pickupStoreId'] != null
              ? _int(json['PickupStoreId'] ?? json['pickupStoreId'])
              : null,
      delegateName: _string(
        json['DelegateName'] ??
            json['delegateName'] ??
            json['DeliveryDelegateFullName'] ??
            json['deliveryDelegateFullName'],
      ),
      deliveryDelegateId:
          json['DeliveryDelegateId'] != null ||
                  json['deliveryDelegateId'] != null
              ? _int(json['DeliveryDelegateId'] ?? json['deliveryDelegateId'])
              : null,
      deliveryDelegateFullName: _string(
        json['DeliveryDelegateFullName'] ?? json['deliveryDelegateFullName'],
      ),
      deliveryDelegatePhone: _string(
        json['DeliveryDelegatePhone'] ?? json['deliveryDelegatePhone'],
      ),
      customerName: _string(json['CustomerName'] ?? json['customerName']),
      customerPhone: _string(json['CustomerPhone'] ?? json['customerPhone']),
      customerAddress: _string(
        json['CustomerAddress'] ?? json['customerAddress'],
      ),
      items: items,
    );
  }

  String get displayOrderNumber {
    if (orderNumber.trim().isNotEmpty) return orderNumber.trim();
    if (customOrderNumber?.trim().isNotEmpty == true) {
      return customOrderNumber!.trim();
    }
    return id.toString();
  }

  String get displayStatus {
    if (shippingStatus?.trim().isNotEmpty == true) {
      return shippingStatus!.trim();
    }
    if (orderStatus.trim().isNotEmpty) return orderStatus.trim();
    if (paymentStatus?.trim().isNotEmpty == true) {
      return paymentStatus!.trim();
    }
    return '-';
  }

  /// Delegate name from either legacy (DelegateName) or new (DeliveryDelegateFullName) API.
  String get displayDelegateName {
    if (!_isBlank(delegateName)) return delegateName!.trim();
    if (!_isBlank(deliveryDelegateFullName)) {
      return deliveryDelegateFullName!.trim();
    }
    return '';
  }

  // Helper method to get status color
  Color get statusColor {
    final status = displayStatus.toLowerCase();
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
    this.orderStatusEnum,
    this.customOrderNumber,
    this.shippingStatus,
    this.paymentStatus,
    this.pdfInvoiceDisabled,
    this.isReOrderAllowed,
    this.isReturnRequestAllowed,
    this.isShippable,
    this.pickupInStore,
    this.pickupAddress,
    this.shippingAddress,
    this.billingAddress,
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
    this.deliveryDelegateId,
    this.deliveryDelegateFullName,
    this.deliveryDelegatePhone,
    this.customerName,
    this.customerPhone,
    this.customerAddress,
    required this.items,
    this.deliveryFee,
    this.deliveryFeeValue,
    this.shippingMethod,
    this.paymentMethod,
  });

  final int id;
  final String orderNumber;
  final String orderStatus;
  final int? orderStatusId;
  final int? orderStatusEnum;
  final String? customOrderNumber;
  final String? shippingStatus;
  final String? paymentStatus;
  final bool? pdfInvoiceDisabled;
  final bool? isReOrderAllowed;
  final bool? isReturnRequestAllowed;
  final bool? isShippable;
  final bool? pickupInStore;
  final OrderAddress? pickupAddress;
  final OrderAddress? shippingAddress;
  final OrderAddress? billingAddress;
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
  final int? deliveryDelegateId;
  final String? deliveryDelegateFullName;
  final String? deliveryDelegatePhone;
  final String? customerName;
  final String? customerPhone;
  final String? customerAddress;
  final List<OrderItemDto> items;
  final String? deliveryFee;
  final double? deliveryFeeValue;
  final String? shippingMethod;
  final String? paymentMethod;

  factory OrderDetailsDto.fromJson(Map<String, dynamic> json) {
    final itemsData = json['Items'] ?? json['items'] ?? [];
    final items =
        (itemsData is List
                ? itemsData.whereType<Map<String, dynamic>>().toList()
                : <Map<String, dynamic>>[])
            .map((item) => OrderItemDto.fromJson(item))
            .toList();

    final pickupAddress = OrderAddress.maybeFrom(
      json['PickupAddress'] ?? json['pickupAddress'],
    );
    final shippingAddress = OrderAddress.maybeFrom(
      json['ShippingAddress'] ?? json['shippingAddress'],
    );
    final billingAddress = OrderAddress.maybeFrom(
      json['BillingAddress'] ?? json['billingAddress'],
    );
    final deliveryAddress = shippingAddress ?? billingAddress;
    final rawName = _string(json['CustomerName'] ?? json['customerName']);
    final rawPhone = _string(json['CustomerPhone'] ?? json['customerPhone']);
    final rawAddress = _string(
      json['CustomerAddress'] ?? json['customerAddress'],
    );
    final resolvedName =
        !_isBlank(rawName) ? rawName : deliveryAddress?.fullName;
    final resolvedPhone =
        !_isBlank(rawPhone) ? rawPhone : deliveryAddress?.phoneNumber;
    final resolvedAddress =
        !_isBlank(rawAddress) ? rawAddress : deliveryAddress?.displayLine;

    return OrderDetailsDto(
      id: _int(json['Id'] ?? json['id']),
      orderNumber:
          _string(
            json['CustomOrderNumber'] ??
                json['customOrderNumber'] ??
                json['OrderNumber'] ??
                json['orderNumber'],
          ) ??
          '',
      orderStatus: _string(json['OrderStatus'] ?? json['orderStatus']) ?? '',
      orderStatusId:
          json['OrderStatusId'] != null || json['orderStatusId'] != null
              ? _int(json['OrderStatusId'] ?? json['orderStatusId'])
              : null,
      orderStatusEnum:
          json['OrderStatusEnum'] != null || json['orderStatusEnum'] != null
              ? _int(json['OrderStatusEnum'] ?? json['orderStatusEnum'])
              : null,
      customOrderNumber: _string(
        json['CustomOrderNumber'] ?? json['customOrderNumber'],
      ),
      shippingStatus: _string(json['ShippingStatus'] ?? json['shippingStatus']),
      paymentStatus: _string(
        json['PaymentMethodStatus'] ??
            json['paymentMethodStatus'] ??
            json['PaymentStatus'] ??
            json['paymentStatus'],
      ),
      pdfInvoiceDisabled:
          json['PdfInvoiceDisabled'] ?? json['pdfInvoiceDisabled'],
      isReOrderAllowed: json['IsReOrderAllowed'] ?? json['isReOrderAllowed'],
      isReturnRequestAllowed:
          json['IsReturnRequestAllowed'] ?? json['isReturnRequestAllowed'],
      isShippable: json['IsShippable'] ?? json['isShippable'],
      pickupInStore: json['PickupInStore'] ?? json['pickupInStore'],
      pickupAddress: pickupAddress,
      shippingAddress: shippingAddress,
      billingAddress: billingAddress,
      orderTotal: _string(json['OrderTotal'] ?? json['orderTotal']) ?? '',
      orderTotalValue: _double(
        json['OrderTotalValue'] ?? json['orderTotalValue'],
      ),
      subTotal:
          _string(json['OrderSubtotal'] ?? json['orderSubtotal']) ??
          _string(json['SubTotal'] ?? json['subTotal']) ??
          '',
      subTotalValue: _double(
        json['OrderSubtotalValue'] ??
            json['orderSubtotalValue'] ??
            json['SubTotalValue'] ??
            json['subTotalValue'],
      ),
      createdOn: _parseDateTimeFlexible(json['CreatedOn'] ?? json['createdOn']),
      fulfillmentType: _string(
        json['FulfillmentType'] ?? json['fulfillmentType'],
      ),
      fulfillmentTypeId:
          json['FulfillmentTypeId'] != null || json['fulfillmentTypeId'] != null
              ? _int(json['FulfillmentTypeId'] ?? json['fulfillmentTypeId'])
              : null,
      pickupStore: _string(json['PickupStore'] ?? json['pickupStore']),
      pickupStoreId:
          json['PickupStoreId'] != null || json['pickupStoreId'] != null
              ? _int(json['PickupStoreId'] ?? json['pickupStoreId'])
              : null,
      delegateName: _string(
        json['DelegateName'] ??
            json['delegateName'] ??
            json['DeliveryDelegateFullName'] ??
            json['deliveryDelegateFullName'],
      ),
      deliveryDelegateId:
          json['DeliveryDelegateId'] != null ||
                  json['deliveryDelegateId'] != null
              ? _int(json['DeliveryDelegateId'] ?? json['deliveryDelegateId'])
              : null,
      deliveryDelegateFullName: _string(
        json['DeliveryDelegateFullName'] ?? json['deliveryDelegateFullName'],
      ),
      deliveryDelegatePhone: _string(
        json['DeliveryDelegatePhone'] ?? json['deliveryDelegatePhone'],
      ),
      customerName: resolvedName,
      customerPhone: resolvedPhone,
      customerAddress: resolvedAddress,
      items: items,
      deliveryFee:
          _string(json['OrderShipping'] ?? json['orderShipping']) ??
          _string(json['DeliveryFee'] ?? json['deliveryFee']),
      deliveryFeeValue:
          json['OrderShippingValue'] != null ||
                  json['orderShippingValue'] != null ||
                  json['DeliveryFeeValue'] != null ||
                  json['deliveryFeeValue'] != null
              ? _double(
                json['OrderShippingValue'] ??
                    json['orderShippingValue'] ??
                    json['DeliveryFeeValue'] ??
                    json['deliveryFeeValue'],
              )
              : null,
      shippingMethod: _string(json['ShippingMethod'] ?? json['shippingMethod']),
      paymentMethod: _string(json['PaymentMethod'] ?? json['paymentMethod']),
    );
  }

  String get displayOrderNumber {
    if (orderNumber.trim().isNotEmpty) return orderNumber.trim();
    if (customOrderNumber?.trim().isNotEmpty == true) {
      return customOrderNumber!.trim();
    }
    return id.toString();
  }

  String get displayStatus {
    if (shippingStatus?.trim().isNotEmpty == true) {
      return shippingStatus!.trim();
    }
    if (orderStatus.trim().isNotEmpty) return orderStatus.trim();
    if (paymentStatus?.trim().isNotEmpty == true) {
      return paymentStatus!.trim();
    }
    return '-';
  }

  OrderAddress? get deliveryAddress => shippingAddress ?? billingAddress;

  String get displayCustomerName {
    if (!_isBlank(customerName)) return customerName!.trim();
    final name = deliveryAddress?.fullName;
    return !_isBlank(name) ? name!.trim() : '';
  }

  String get displayCustomerPhone {
    if (!_isBlank(customerPhone)) return customerPhone!.trim();
    final phone = deliveryAddress?.phoneNumber;
    return !_isBlank(phone) ? phone!.trim() : '';
  }

  String get displayCustomerAddress {
    if (!_isBlank(customerAddress)) return customerAddress!.trim();
    final line = deliveryAddress?.displayLine;
    return !_isBlank(line) ? line!.trim() : '';
  }

  String get displayPickupStore {
    if (!_isBlank(pickupStore)) return pickupStore!.trim();
    final line = pickupAddress?.displayLine;
    return !_isBlank(line) ? line!.trim() : '';
  }

  /// Delegate name from either legacy (DelegateName) or new (DeliveryDelegateFullName) API.
  String get displayDelegateName {
    if (!_isBlank(delegateName)) return delegateName!.trim();
    if (!_isBlank(deliveryDelegateFullName)) {
      return deliveryDelegateFullName!.trim();
    }
    return '';
  }

  // Helper method to get status color
  Color get statusColor {
    final status = displayStatus.toLowerCase();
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
