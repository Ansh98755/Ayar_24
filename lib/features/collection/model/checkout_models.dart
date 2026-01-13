import 'package:ayar_app/features/profile/data/address_models.dart';

// Helper functions for parsing
int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

bool _bool(dynamic value) => value is bool ? value : value == true;

String? _string(dynamic value) => value?.toString();

// Address DTO (reused from checkout)
class AddressDto {
  const AddressDto({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.company,
    this.countryId,
    this.countryName,
    this.stateProvinceId,
    this.stateProvinceName,
    this.county,
    this.city,
    this.address1,
    this.address2,
    this.zipPostalCode,
    this.phoneNumber,
    this.faxNumber,
  });

  final int id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? company;
  final int? countryId;
  final String? countryName;
  final int? stateProvinceId;
  final String? stateProvinceName;
  final String? county;
  final String? city;
  final String? address1;
  final String? address2;
  final String? zipPostalCode;
  final String? phoneNumber;
  final String? faxNumber;

  factory AddressDto.fromJson(Map<String, dynamic> json) {
    return AddressDto(
      id: _int(json['Id'] ?? json['id']),
      firstName: _string(json['FirstName'] ?? json['firstName']),
      lastName: _string(json['LastName'] ?? json['lastName']),
      email: _string(json['Email'] ?? json['email']),
      company: _string(json['Company'] ?? json['company']),
      countryId: (() {
        final countryIdData = json['CountryId'] ?? json['countryId'];
        if (countryIdData == null) return null;
        return _int(countryIdData);
      })(),
      countryName: _string(json['CountryName'] ?? json['countryName']),
      stateProvinceId: (() {
        final stateProvinceData =
            json['StateProvinceId'] ?? json['stateProvinceId'];
        if (stateProvinceData == null) return null;
        return _int(stateProvinceData);
      })(),
      stateProvinceName: _string(
        json['StateProvinceName'] ?? json['stateProvinceName'],
      ),
      county: _string(json['County'] ?? json['county']),
      city: _string(json['City'] ?? json['city']),
      address1: _string(json['Address1'] ?? json['address1']),
      address2: _string(json['Address2'] ?? json['address2']),
      zipPostalCode: _string(json['ZipPostalCode'] ?? json['zipPostalCode']),
      phoneNumber: _string(json['PhoneNumber'] ?? json['phoneNumber']),
      faxNumber: _string(json['FaxNumber'] ?? json['faxNumber']),
    );
  }
}

// Checkout Billing Address DTO
class CheckoutBillingAddressDto {
  const CheckoutBillingAddressDto({
    this.existingAddresses,
    this.invalidExistingAddresses,
    this.billingNewAddress,
    this.shipToSameAddress = false,
    this.shipToSameAddressAllowed = false,
    this.newAddressPreselected = false,
    this.euVatEnabled = false,
    this.euVatEnabledForGuests = false,
    this.vatNumber,
  });

  final List<AddressDto>? existingAddresses;
  final List<AddressDto>? invalidExistingAddresses;
  final AddressDto? billingNewAddress;
  final bool shipToSameAddress;
  final bool shipToSameAddressAllowed;
  final bool newAddressPreselected;
  final bool euVatEnabled;
  final bool euVatEnabledForGuests;
  final String? vatNumber;

  factory CheckoutBillingAddressDto.fromJson(Map<String, dynamic> json) {
    return CheckoutBillingAddressDto(
      existingAddresses:
          (json['ExistingAddresses'] ?? json['existingAddresses'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(AddressDto.fromJson)
              .toList(),
      invalidExistingAddresses:
          (json['InvalidExistingAddresses'] ??
                  json['invalidExistingAddresses'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(AddressDto.fromJson)
              .toList(),
      billingNewAddress: (() {
        final billingNewAddressData =
            json['BillingNewAddress'] ?? json['billingNewAddress'];
        if (billingNewAddressData == null) return null;
        return AddressDto.fromJson(
          billingNewAddressData as Map<String, dynamic>,
        );
      })(),
      shipToSameAddress: _bool(
        json['ShipToSameAddress'] ?? json['shipToSameAddress'],
      ),
      shipToSameAddressAllowed: _bool(
        json['ShipToSameAddressAllowed'] ?? json['shipToSameAddressAllowed'],
      ),
      newAddressPreselected: _bool(
        json['NewAddressPreselected'] ?? json['newAddressPreselected'],
      ),
      euVatEnabled: _bool(json['EuVatEnabled'] ?? json['euVatEnabled']),
      euVatEnabledForGuests: _bool(
        json['EuVatEnabledForGuests'] ?? json['euVatEnabledForGuests'],
      ),
      vatNumber: _string(json['VatNumber'] ?? json['vatNumber']),
    );
  }
}

// Checkout DTO
class CheckoutDto {
  const CheckoutDto({
    this.shippingRequired = false,
    this.disableBillingAddressCheckoutStep = false,
    this.displayCaptcha = false,
    this.isReCaptchaV3 = false,
    this.reCaptchaPublicKey,
    this.subTotal,
    this.billingAddress,
  });

  final bool shippingRequired;
  final bool disableBillingAddressCheckoutStep;
  final bool displayCaptcha;
  final bool isReCaptchaV3;
  final String? reCaptchaPublicKey;
  final String? subTotal;
  final CheckoutBillingAddressDto? billingAddress;

  factory CheckoutDto.fromJson(Map<String, dynamic> json) {
    return CheckoutDto(
      shippingRequired: _bool(
        json['ShippingRequired'] ?? json['shippingRequired'],
      ),
      disableBillingAddressCheckoutStep: _bool(
        json['DisableBillingAddressCheckoutStep'] ??
            json['disableBillingAddressCheckoutStep'],
      ),
      displayCaptcha: _bool(json['DisplayCaptcha'] ?? json['displayCaptcha']),
      isReCaptchaV3: _bool(json['IsReCaptchaV3'] ?? json['isReCaptchaV3']),
      reCaptchaPublicKey: _string(
        json['ReCaptchaPublicKey'] ?? json['reCaptchaPublicKey'],
      ),
      subTotal: _string(json['SubTotal'] ?? json['subTotal']),
      billingAddress: (() {
        final billingAddressData =
            json['BillingAddress'] ?? json['billingAddress'];
        if (billingAddressData == null) return null;
        return CheckoutBillingAddressDto.fromJson(
          billingAddressData as Map<String, dynamic>,
        );
      })(),
    );
  }
}

// Save Billing Address Request
class SaveBillingAddressRequestDto {
  const SaveBillingAddressRequestDto({
    this.addressId,
    this.billingNewAddress,
    this.shipToSameAddress = false,
    this.vatNumber,
  });

  final int? addressId;
  final AddressRequest? billingNewAddress;
  final bool shipToSameAddress;
  final String? vatNumber;

  Map<String, dynamic> toJson() {
    return {
      'AddressId': addressId,
      'BillingNewAddress': billingNewAddress?.toJson(),
      'ShipToSameAddress': shipToSameAddress,
      'VatNumber': vatNumber,
    }..removeWhere((_, value) => value == null);
  }
}

// Checkout Shipping Address DTO
class CheckoutShippingAddressDto {
  const CheckoutShippingAddressDto({
    this.existingAddresses,
    this.invalidExistingAddresses,
    this.shippingNewAddress,
    this.newAddressPreselected = false,
    this.selectedBillingAddress = 0,
    this.displayPickupInStore = false,
    this.pickupPointsModel,
  });

  final List<AddressDto>? existingAddresses;
  final List<AddressDto>? invalidExistingAddresses;
  final AddressDto? shippingNewAddress;
  final bool newAddressPreselected;
  final int selectedBillingAddress;
  final bool displayPickupInStore;
  final CheckoutPickupPointsDto? pickupPointsModel;

  factory CheckoutShippingAddressDto.fromJson(Map<String, dynamic> json) {
    return CheckoutShippingAddressDto(
      existingAddresses:
          (json['ExistingAddresses'] ?? json['existingAddresses'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(AddressDto.fromJson)
              .toList(),
      invalidExistingAddresses:
          (json['InvalidExistingAddresses'] ??
                  json['invalidExistingAddresses'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(AddressDto.fromJson)
              .toList(),
      shippingNewAddress: (() {
        final shippingNewAddressData =
            json['ShippingNewAddress'] ?? json['shippingNewAddress'];
        if (shippingNewAddressData == null) return null;
        return AddressDto.fromJson(
          shippingNewAddressData as Map<String, dynamic>,
        );
      })(),
      newAddressPreselected: _bool(
        json['NewAddressPreselected'] ?? json['newAddressPreselected'],
      ),
      selectedBillingAddress: _int(
        json['SelectedBillingAddress'] ?? json['selectedBillingAddress'],
      ),
      displayPickupInStore: _bool(
        json['DisplayPickupInStore'] ?? json['displayPickupInStore'],
      ),
      pickupPointsModel: (() {
        final pickupPointsModelData =
            json['PickupPointsModel'] ?? json['pickupPointsModel'];
        if (pickupPointsModelData == null) return null;
        return CheckoutPickupPointsDto.fromJson(
          pickupPointsModelData as Map<String, dynamic>,
        );
      })(),
    );
  }
}

// Save Shipping Address Request
class SaveShippingAddressRequestDto {
  const SaveShippingAddressRequestDto({
    this.addressId,
    this.shippingNewAddress,
    this.pickupInStore = false,
    this.pickupPointId,
    this.selectedDeliveryDelegateId,
  });

  final int? addressId;
  final AddressRequest? shippingNewAddress;
  final bool pickupInStore;
  final int? pickupPointId;
  final int? selectedDeliveryDelegateId;

  Map<String, dynamic> toJson() {
    return {
      'AddressId': addressId,
      'ShippingNewAddress': shippingNewAddress?.toJson(),
      'PickupInStore': pickupInStore,
      'PickupPointId': pickupPointId,
      'SelectedDeliveryDelegateId': selectedDeliveryDelegateId,
    }..removeWhere((_, value) => value == null);
  }
}

// Delivery Delegate DTO
class DeliveryDelegateDto {
  const DeliveryDelegateDto({
    required this.id,
    this.name,
    this.civilId,
    this.phoneNumber,
  });

  final int id;
  final String? name;
  final String? civilId;
  final String? phoneNumber;

  factory DeliveryDelegateDto.fromJson(Map<String, dynamic> json) {
    return DeliveryDelegateDto(
      id: _int(json['Id'] ?? json['id']),
      name: _string(json['Name'] ?? json['name']),
      civilId: _string(json['CivilId'] ?? json['civilId']),
      phoneNumber: _string(json['PhoneNumber'] ?? json['phoneNumber']),
    );
  }
}

// Pickup Point DTO
class PickupPointDto {
  const PickupPointDto({
    required this.id,
    this.name,
    this.description,
    this.address,
    this.city,
    this.zipPostalCode,
    this.countryName,
    this.openingHours,
    this.pickupFee,
    this.displayOrder = 0,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String? name;
  final String? description;
  final String? address;
  final String? city;
  final String? zipPostalCode;
  final String? countryName;
  final String? openingHours;
  final String? pickupFee;
  final int displayOrder;
  final double? latitude;
  final double? longitude;

  factory PickupPointDto.fromJson(Map<String, dynamic> json) {
    return PickupPointDto(
      id: _int(json['Id'] ?? json['id']),
      name: _string(json['Name'] ?? json['name']),
      description: _string(json['Description'] ?? json['description']),
      address: _string(json['Address'] ?? json['address']),
      city: _string(json['City'] ?? json['city']),
      zipPostalCode: _string(json['ZipPostalCode'] ?? json['zipPostalCode']),
      countryName: _string(json['CountryName'] ?? json['countryName']),
      openingHours: _string(json['OpeningHours'] ?? json['openingHours']),
      pickupFee: _string(json['PickupFee'] ?? json['pickupFee']),
      displayOrder: _int(json['DisplayOrder'] ?? json['displayOrder']),
      latitude: (() {
        final latitudeData = json['Latitude'] ?? json['latitude'];
        if (latitudeData == null) return null;
        return _double(latitudeData);
      })(),
      longitude: (() {
        final longitudeData = json['Longitude'] ?? json['longitude'];
        if (longitudeData == null) return null;
        return _double(longitudeData);
      })(),
    );
  }
}

// Checkout Pickup Points DTO
class CheckoutPickupPointsDto {
  const CheckoutPickupPointsDto({
    this.pickupPoints,
    this.allowPickupInStore = false,
    this.pickupInStore = false,
    this.pickupInStoreOnly = false,
    this.displayPickupPointsOnMap = false,
    this.googleMapsApiKey,
    this.warnings,
    this.selectedDeliveryDelegateId,
    this.deliveryDelegates,
  });

  final List<PickupPointDto>? pickupPoints;
  final bool allowPickupInStore;
  final bool pickupInStore;
  final bool pickupInStoreOnly;
  final bool displayPickupPointsOnMap;
  final String? googleMapsApiKey;
  final List<String>? warnings;
  final int? selectedDeliveryDelegateId;
  final List<DeliveryDelegateDto>? deliveryDelegates;

  factory CheckoutPickupPointsDto.fromJson(Map<String, dynamic> json) {
    return CheckoutPickupPointsDto(
      pickupPoints:
          (json['PickupPoints'] ?? json['pickupPoints'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(PickupPointDto.fromJson)
              .toList(),
      allowPickupInStore: _bool(
        json['AllowPickupInStore'] ?? json['allowPickupInStore'],
      ),
      pickupInStore: _bool(json['PickupInStore'] ?? json['pickupInStore']),
      pickupInStoreOnly: _bool(
        json['PickupInStoreOnly'] ?? json['pickupInStoreOnly'],
      ),
      displayPickupPointsOnMap: _bool(
        json['DisplayPickupPointsOnMap'] ?? json['displayPickupPointsOnMap'],
      ),
      googleMapsApiKey: _string(
        json['GoogleMapsApiKey'] ?? json['googleMapsApiKey'],
      ),
      warnings:
          (json['Warnings'] ?? json['warnings'] as List?)
              ?.whereType<String>()
              .toList(),
      selectedDeliveryDelegateId:
          json['SelectedDeliveryDelegateId'] ??
                  json['selectedDeliveryDelegateId'] != null
              ? _int(
                json['SelectedDeliveryDelegateId'] ??
                    json['selectedDeliveryDelegateId'],
              )
              : null,
      deliveryDelegates:
          (json['DeliveryDelegates'] ?? json['deliveryDelegates'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(DeliveryDelegateDto.fromJson)
              .toList(),
    );
  }
}

// Shipping Method DTO
class ShippingMethodDto {
  const ShippingMethodDto({
    required this.shippingRateComputationMethodSystemName,
    required this.name,
    this.description,
    this.fee,
    required this.selected,
    this.shippingOption,
    this.displayOrder = 0,
  });

  final String shippingRateComputationMethodSystemName;
  final String name;
  final String? description;
  final String? fee;
  final bool selected;
  final String? shippingOption;
  final int? displayOrder;

  factory ShippingMethodDto.fromJson(Map<String, dynamic> json) {
    return ShippingMethodDto(
      shippingRateComputationMethodSystemName:
          _string(
            json['ShippingRateComputationMethodSystemName'] ??
                json['shippingRateComputationMethodSystemName'],
          ) ??
          '',
      name: _string(json['Name'] ?? json['name']) ?? '',
      description: _string(json['Description'] ?? json['description']),
      fee: _string(json['Fee'] ?? json['fee']),
      selected: _bool(json['Selected'] ?? json['selected']),
      shippingOption: _string(json['ShippingOption'] ?? json['shippingOption']),
      displayOrder: (() {
        final displayOrderData = json['DisplayOrder'] ?? json['displayOrder'];
        if (displayOrderData == null) return null;
        return _int(displayOrderData);
      })(),
    );
  }
}

// Checkout Shipping Method DTO
class CheckoutShippingMethodDto {
  const CheckoutShippingMethodDto({
    this.shippingMethods,
    this.notifyCustomerAboutShippingFromMultipleLocations = false,
    this.warnings,
    this.displayPickupInStore = false,
    this.pickupPointsModel,
  });

  final List<ShippingMethodDto>? shippingMethods;
  final bool notifyCustomerAboutShippingFromMultipleLocations;
  final List<String>? warnings;
  final bool displayPickupInStore;
  final CheckoutPickupPointsDto? pickupPointsModel;

  factory CheckoutShippingMethodDto.fromJson(Map<String, dynamic> json) {
    return CheckoutShippingMethodDto(
      shippingMethods:
          (json['ShippingMethods'] ?? json['shippingMethods'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(ShippingMethodDto.fromJson)
              .toList(),
      notifyCustomerAboutShippingFromMultipleLocations: _bool(
        json['NotifyCustomerAboutShippingFromMultipleLocations'] ??
            json['notifyCustomerAboutShippingFromMultipleLocations'],
      ),
      warnings:
          (json['Warnings'] ?? json['warnings'] as List?)
              ?.whereType<String>()
              .toList(),
      displayPickupInStore: _bool(
        json['DisplayPickupInStore'] ?? json['displayPickupInStore'],
      ),
      pickupPointsModel: (() {
        final pickupPointsModelData =
            json['PickupPointsModel'] ?? json['pickupPointsModel'];
        if (pickupPointsModelData == null) return null;
        return CheckoutPickupPointsDto.fromJson(
          pickupPointsModelData as Map<String, dynamic>,
        );
      })(),
    );
  }
}

// Save Shipping Method Request
class SaveShippingMethodRequestDto {
  const SaveShippingMethodRequestDto({
    this.shippingOption,
    this.pickupInStore = false,
    this.pickupPointId,
  });

  final String? shippingOption;
  final bool pickupInStore;
  final int? pickupPointId;

  Map<String, dynamic> toJson() {
    return {
      'ShippingOption': shippingOption,
      'PickupInStore': pickupInStore,
      'PickupPointId': pickupPointId,
    }..removeWhere((_, value) => value == null);
  }
}

// Company Bank Account DTO
class CompanyBankAccountDto {
  const CompanyBankAccountDto({
    required this.id,
    this.bankName,
    this.accountNumber,
    this.iban,
    this.swiftCode,
  });

  final int id;
  final String? bankName;
  final String? accountNumber;
  final String? iban;
  final String? swiftCode;

  factory CompanyBankAccountDto.fromJson(Map<String, dynamic> json) {
    return CompanyBankAccountDto(
      id: _int(json['Id'] ?? json['id']),
      bankName: _string(json['BankName'] ?? json['bankName']),
      accountNumber: _string(json['AccountNumber'] ?? json['accountNumber']),
      iban: _string(json['Iban'] ?? json['iban']),
      swiftCode: _string(json['SwiftCode'] ?? json['swiftCode']),
    );
  }
}

// Payment Method DTO
class PaymentMethodDto {
  const PaymentMethodDto({
    this.paymentMethodSystemName,
    this.name,
    this.description,
    this.fee,
    this.selected = false,
    this.logoUrl,
    this.walletBalance,
    this.walletBalanceFormatted,
    this.amountToBeTransferred,
    this.companyBankAccounts,
  });

  final String? paymentMethodSystemName;
  final String? name;
  final String? description;
  final String? fee;
  final bool selected;
  final String? logoUrl;
  final double? walletBalance;
  final String? walletBalanceFormatted;
  final String? amountToBeTransferred;
  final List<CompanyBankAccountDto>? companyBankAccounts;

  factory PaymentMethodDto.fromJson(Map<String, dynamic> json) {
    return PaymentMethodDto(
      paymentMethodSystemName: _string(
        json['PaymentMethodSystemName'] ?? json['paymentMethodSystemName'],
      ),
      name: _string(json['Name'] ?? json['name']),
      description: _string(json['Description'] ?? json['description']),
      fee: _string(json['Fee'] ?? json['fee']),
      selected: _bool(json['Selected'] ?? json['selected']),
      logoUrl: _string(json['LogoUrl'] ?? json['logoUrl']),
      walletBalance: (() {
        final walletBalanceData =
            json['WalletBalance'] ?? json['walletBalance'];
        if (walletBalanceData == null) return null;
        return _double(walletBalanceData);
      })(),
      walletBalanceFormatted: _string(
        json['WalletBalanceFormatted'] ?? json['walletBalanceFormatted'],
      ),
      amountToBeTransferred: _string(
        json['AmountToBeTransferred'] ?? json['amountToBeTransferred'],
      ),
      companyBankAccounts:
          (json['CompanyBankAccounts'] ?? json['companyBankAccounts'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(CompanyBankAccountDto.fromJson)
              .toList(),
    );
  }
}

// Checkout Payment Method DTO
class CheckoutPaymentMethodDto {
  const CheckoutPaymentMethodDto({
    this.paymentMethods,
    this.displayRewardPoints = false,
    this.rewardPointsBalance = 0,
    this.rewardPointsToUse = 0,
    this.rewardPointsToUseAmount,
    this.rewardPointsEnoughToPayForOrder = false,
    this.useRewardPoints = false,
  });

  final List<PaymentMethodDto>? paymentMethods;
  final bool displayRewardPoints;
  final int rewardPointsBalance;
  final int rewardPointsToUse;
  final String? rewardPointsToUseAmount;
  final bool rewardPointsEnoughToPayForOrder;
  final bool useRewardPoints;

  factory CheckoutPaymentMethodDto.fromJson(Map<String, dynamic> json) {
    return CheckoutPaymentMethodDto(
      paymentMethods:
          (json['PaymentMethods'] ?? json['paymentMethods'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(PaymentMethodDto.fromJson)
              .toList(),
      displayRewardPoints: _bool(
        json['DisplayRewardPoints'] ?? json['displayRewardPoints'],
      ),
      rewardPointsBalance: _int(
        json['RewardPointsBalance'] ?? json['rewardPointsBalance'],
      ),
      rewardPointsToUse: _int(
        json['RewardPointsToUse'] ?? json['rewardPointsToUse'],
      ),
      rewardPointsToUseAmount: _string(
        json['RewardPointsToUseAmount'] ?? json['rewardPointsToUseAmount'],
      ),
      rewardPointsEnoughToPayForOrder: _bool(
        json['RewardPointsEnoughToPayForOrder'] ??
            json['rewardPointsEnoughToPayForOrder'],
      ),
      useRewardPoints: _bool(
        json['UseRewardPoints'] ?? json['useRewardPoints'],
      ),
    );
  }
}

// Save Payment Method Request
class SavePaymentMethodRequestDto {
  const SavePaymentMethodRequestDto({
    this.paymentMethodSystemName,
    this.useRewardPoints = false,
    this.bankTransferDownloadId,
  });

  final String? paymentMethodSystemName;
  final bool useRewardPoints;
  final int? bankTransferDownloadId;

  Map<String, dynamic> toJson() {
    return {
      'PaymentMethodSystemName': paymentMethodSystemName,
      'UseRewardPoints': useRewardPoints,
      'BankTransferDownloadId': bankTransferDownloadId,
    }..removeWhere((_, value) => value == null);
  }
}

// Confirm Order Request
class ConfirmOrderRequestDto {
  const ConfirmOrderRequestDto({this.captchaToken});

  final String? captchaToken;

  Map<String, dynamic> toJson() {
    return {'CaptchaToken': captchaToken}
      ..removeWhere((_, value) => value == null);
  }
}

// Checkout Response DTO
class CheckoutResponseDto {
  const CheckoutResponseDto({
    required this.success,
    this.message,
    this.errors,
    this.orderId,
    this.redirectUrl,
  });

  final bool success;
  final String? message;
  final List<String>? errors;
  final int? orderId;
  final String? redirectUrl;

  factory CheckoutResponseDto.fromJson(Map<String, dynamic> json) {
    return CheckoutResponseDto(
      success: _bool(json['Success'] ?? json['success']),
      message: _string(json['Message'] ?? json['message']),
      errors:
          (json['Errors'] ?? json['errors'] as List?)
              ?.whereType<String>()
              .toList(),
      orderId: (() {
        final orderIdData = json['OrderId'] ?? json['orderId'];
        if (orderIdData == null) return null;
        return _int(orderIdData);
      })(),
      redirectUrl: _string(json['RedirectUrl'] ?? json['redirectUrl']),
    );
  }
}
