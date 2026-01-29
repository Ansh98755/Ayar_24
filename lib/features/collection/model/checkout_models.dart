import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:flutter/foundation.dart';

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
    this.addressLine,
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
  final String? addressLine;

  factory AddressDto.fromJson(Map<String, dynamic> json) {
    return AddressDto(
      id: _int(json['Id'] ?? json['id']),
      firstName: _string(json['FirstName'] ?? json['firstName']),
      lastName: _string(json['LastName'] ?? json['lastName']),
      email: _string(json['Email'] ?? json['email']),
      company: _string(json['Company'] ?? json['company']),
      countryId:
          (() {
            final countryIdData = json['CountryId'] ?? json['countryId'];
            if (countryIdData == null) return null;
            return _int(countryIdData);
          })(),
      countryName: _string(json['CountryName'] ?? json['countryName']),
      stateProvinceId:
          (() {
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
      addressLine: _string(json['AddressLine'] ?? json['addressLine']),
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
    final existingAddressesData =
        json['ExistingAddresses'] ?? json['existingAddresses'];
    List<AddressDto>? existingAddresses;
    if (existingAddressesData != null && existingAddressesData is List) {
      try {
        existingAddresses =
            existingAddressesData
                .whereType<Map<String, dynamic>>()
                .map((item) => AddressDto.fromJson(item))
                .toList();
      } catch (e) {
        debugPrint('Error parsing existingAddresses: $e');
        existingAddresses = [];
      }
    }

    final invalidExistingAddressesData =
        json['InvalidExistingAddresses'] ?? json['invalidExistingAddresses'];
    List<AddressDto>? invalidExistingAddresses;
    if (invalidExistingAddressesData != null &&
        invalidExistingAddressesData is List) {
      try {
        invalidExistingAddresses =
            invalidExistingAddressesData
                .whereType<Map<String, dynamic>>()
                .map((item) => AddressDto.fromJson(item))
                .toList();
      } catch (e) {
        debugPrint('Error parsing invalidExistingAddresses: $e');
        invalidExistingAddresses = [];
      }
    }

    return CheckoutBillingAddressDto(
      existingAddresses: existingAddresses,
      invalidExistingAddresses: invalidExistingAddresses,
      billingNewAddress:
          (() {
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
      billingAddress:
          (() {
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
    this.billingAddressId,
    this.billingNewAddress,
    this.shipToSameAddress = false,
    this.vatNumber,
  });

  final int? billingAddressId;
  final AddressRequest? billingNewAddress;
  final bool shipToSameAddress;
  final String? vatNumber;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{'ShipToSameAddress': shipToSameAddress};

    // If billingAddressId is provided, use it (for selecting existing address)
    if (billingAddressId != null) {
      json['BillingAddressId'] = billingAddressId;
    }

    // If billingNewAddress is provided, use it (for adding new address)
    if (billingNewAddress != null) {
      json['BillingNewAddress'] = billingNewAddress!.toJson();
      // When adding new address, set billingAddressId to 0 if not already set
      if (billingAddressId == null) {
        json['BillingAddressId'] = 0;
      }
    }

    // Add vatNumber if provided
    if (vatNumber != null && vatNumber!.isNotEmpty) {
      json['VatNumber'] = vatNumber;
    }

    return json;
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
    List<AddressDto>? parseAddressList(dynamic data) {
      if (data == null) return null;
      if (data is! List) return null;
      try {
        return data
            .whereType<Map<String, dynamic>>()
            .map(AddressDto.fromJson)
            .toList();
      } catch (e) {
        debugPrint('Error parsing address list: $e');
        return null;
      }
    }

    return CheckoutShippingAddressDto(
      existingAddresses: parseAddressList(
        json['ExistingAddresses'] ?? json['existingAddresses'],
      ),
      invalidExistingAddresses: parseAddressList(
        json['InvalidExistingAddresses'] ?? json['invalidExistingAddresses'],
      ),
      shippingNewAddress:
          (() {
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
      pickupPointsModel:
          (() {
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
    this.shippingAddressId,
    this.shippingNewAddress,
    this.pickupInStore = false,
    this.pickupPointId,
    this.deliveryDelegateId,
  });

  final int? shippingAddressId;
  final AddressRequest? shippingNewAddress;
  final bool pickupInStore;
  final String? pickupPointId;
  final int? deliveryDelegateId;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    // shippingAddressId (required, use 0 if not provided)
    json['shippingAddressId'] = shippingAddressId ?? 0;

    // shippingNewAddress (only include if provided)
    if (shippingNewAddress != null) {
      json['shippingNewAddress'] = shippingNewAddress!.toJson();
    }

    // pickupInStore
    json['pickupInStore'] = pickupInStore;

    // pickupPointId (as string, only include if provided)
    if (pickupPointId != null) {
      json['pickupPointId'] = pickupPointId;
    }

    // deliveryDelegateId (only include if provided)
    if (deliveryDelegateId != null) {
      json['deliveryDelegateId'] = deliveryDelegateId;
    }

    return json;
  }
}

// Delivery Delegate DTO
class DeliveryDelegateDto {
  const DeliveryDelegateDto({
    required this.id,
    this.customerId,
    this.fullName,
    this.phone,
    this.identificationDocumentUrl,
    this.name,
    this.civilId,
    this.phoneNumber,
  });

  final int id;
  final int? customerId;
  final String? fullName;
  final String? phone;
  final String? identificationDocumentUrl;
  // Legacy fields for backward compatibility
  final String? name;
  final String? civilId;
  final String? phoneNumber;

  factory DeliveryDelegateDto.fromJson(Map<String, dynamic> json) {
    return DeliveryDelegateDto(
      id: _int(json['Id'] ?? json['id']),
      customerId:
          (() {
            final customerIdData = json['CustomerId'] ?? json['customerId'];
            if (customerIdData == null) return null;
            return _int(customerIdData);
          })(),
      fullName: _string(json['FullName'] ?? json['fullName']),
      phone: _string(json['Phone'] ?? json['phone']),
      identificationDocumentUrl: _string(
        json['IdentificationDocumentUrl'] ?? json['identificationDocumentUrl'],
      ),
      // Legacy fields - use new fields as fallback
      name: _string(
        json['Name'] ?? json['name'] ?? json['FullName'] ?? json['fullName'],
      ),
      civilId: _string(json['CivilId'] ?? json['civilId']),
      phoneNumber: _string(
        json['PhoneNumber'] ??
            json['phoneNumber'] ??
            json['Phone'] ??
            json['phone'],
      ),
    );
  }
}

// Pickup Point DTO
class PickupPointDto {
  const PickupPointDto({
    required this.id,
    this.name,
    this.description,
    this.providerSystemName,
    this.address,
    this.city,
    this.county,
    this.stateName,
    this.zipPostalCode,
    this.countryName,
    this.openingHours,
    this.pickupFee,
    this.pickupFeeValue,
    this.addressLine,
    this.isPreSelected = false,
    this.displayOrder = 0,
    this.transitDays,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String? name;
  final String? description;
  final String? providerSystemName;
  final String? address;
  final String? city;
  final String? county;
  final String? stateName;
  final String? zipPostalCode;
  final String? countryName;
  final String? openingHours;
  final String? pickupFee;
  final double? pickupFeeValue;
  final String? addressLine;
  final bool isPreSelected;
  final int displayOrder;
  final String? transitDays;
  final double? latitude;
  final double? longitude;

  factory PickupPointDto.fromJson(Map<String, dynamic> json) {
    // Handle ID as string or int
    final idData = json['Id'] ?? json['id'];
    final id = idData is String ? int.tryParse(idData) ?? 0 : _int(idData);

    return PickupPointDto(
      id: id,
      name: _string(json['Name'] ?? json['name']),
      description: _string(json['Description'] ?? json['description']),
      providerSystemName: _string(
        json['ProviderSystemName'] ?? json['providerSystemName'],
      ),
      address: _string(json['Address'] ?? json['address']),
      city: _string(json['City'] ?? json['city']),
      county: _string(json['County'] ?? json['county']),
      stateName: _string(json['StateName'] ?? json['stateName']),
      zipPostalCode: _string(json['ZipPostalCode'] ?? json['zipPostalCode']),
      countryName: _string(json['CountryName'] ?? json['countryName']),
      openingHours: _string(json['OpeningHours'] ?? json['openingHours']),
      pickupFee: _string(json['PickupFee'] ?? json['pickupFee']),
      pickupFeeValue:
          (() {
            final feeValueData =
                json['PickupFeeValue'] ?? json['pickupFeeValue'];
            if (feeValueData == null) return null;
            return _double(feeValueData);
          })(),
      addressLine: _string(json['AddressLine'] ?? json['addressLine']),
      isPreSelected: _bool(json['IsPreSelected'] ?? json['isPreSelected']),
      displayOrder: _int(json['DisplayOrder'] ?? json['displayOrder']),
      transitDays: _string(json['TransitDays'] ?? json['transitDays']),
      latitude:
          (() {
            final latitudeData = json['Latitude'] ?? json['latitude'];
            if (latitudeData == null) return null;
            return _double(latitudeData);
          })(),
      longitude:
          (() {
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
    final pickupPointsData = json['PickupPoints'] ?? json['pickupPoints'];
    List<PickupPointDto>? pickupPoints;
    if (pickupPointsData != null && pickupPointsData is List) {
      pickupPoints =
          pickupPointsData
              .whereType<Map<String, dynamic>>()
              .map((item) => PickupPointDto.fromJson(item))
              .toList();
    }

    final deliveryDelegatesData =
        json['DeliveryDelegates'] ?? json['deliveryDelegates'];
    List<DeliveryDelegateDto>? deliveryDelegates;
    if (deliveryDelegatesData != null && deliveryDelegatesData is List) {
      deliveryDelegates =
          deliveryDelegatesData
              .whereType<Map<String, dynamic>>()
              .map((item) => DeliveryDelegateDto.fromJson(item))
              .toList();
    }

    return CheckoutPickupPointsDto(
      pickupPoints: pickupPoints,
      deliveryDelegates: deliveryDelegates,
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
    this.rate,
    required this.selected,
    this.shippingOption,
    this.displayOrder = 0,
  });

  final String shippingRateComputationMethodSystemName;
  final String name;
  final String? description;
  final String? fee;
  final double? rate;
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
      rate:
          (() {
            final rateData = json['Rate'] ?? json['rate'];
            if (rateData == null) return null;
            return _double(rateData);
          })(),
      selected: _bool(json['Selected'] ?? json['selected']),
      shippingOption: _string(json['ShippingOption'] ?? json['shippingOption']),
      displayOrder:
          (() {
            final displayOrderData =
                json['DisplayOrder'] ?? json['displayOrder'];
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
    final shippingMethodsData =
        json['ShippingMethods'] ?? json['shippingMethods'];
    List<ShippingMethodDto>? shippingMethods;
    if (shippingMethodsData != null && shippingMethodsData is List) {
      shippingMethods =
          shippingMethodsData
              .whereType<Map<String, dynamic>>()
              .map((item) => ShippingMethodDto.fromJson(item))
              .toList();
    }

    return CheckoutShippingMethodDto(
      shippingMethods: shippingMethods,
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
      pickupPointsModel:
          (() {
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
    required this.bankId,
    this.bankName,
    this.beneficiaryName,
    this.accountNumber,
    this.iban,
    this.swiftCode,
  });

  final int bankId;
  final String? bankName;
  final String? beneficiaryName;
  final String? accountNumber;
  final String? iban;
  final String? swiftCode;

  factory CompanyBankAccountDto.fromJson(Map<String, dynamic> json) {
    return CompanyBankAccountDto(
      bankId: _int(
        json['BankId'] ?? json['bankId'] ?? json['Id'] ?? json['id'],
      ),
      bankName: _string(json['BankName'] ?? json['bankName']),
      beneficiaryName: _string(
        json['BeneficiaryName'] ?? json['beneficiaryName'],
      ),
      accountNumber: _string(json['AccountNumber'] ?? json['accountNumber']),
      iban: _string(json['IBAN'] ?? json['iban'] ?? json['Iban']),
      swiftCode: _string(json['SwiftCode'] ?? json['swiftCode']),
    );
  }

  // Legacy getter for backward compatibility
  int get id => bankId;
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
      walletBalance:
          (() {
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
          (() {
            final companyBankAccountsData =
                json['CompanyBankAccounts'] ?? json['companyBankAccounts'];
            List<CompanyBankAccountDto>? companyBankAccounts;
            if (companyBankAccountsData != null &&
                companyBankAccountsData is List) {
              try {
                companyBankAccounts =
                    companyBankAccountsData
                        .whereType<Map<String, dynamic>>()
                        .map((item) => CompanyBankAccountDto.fromJson(item))
                        .toList();
              } catch (e) {
                debugPrint('Error parsing companyBankAccounts: $e');
                companyBankAccounts = [];
              }
            }
            return companyBankAccounts;
          })(),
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
    final paymentMethodsData = json['PaymentMethods'] ?? json['paymentMethods'];
    List<PaymentMethodDto>? paymentMethods;
    if (paymentMethodsData != null && paymentMethodsData is List) {
      try {
        paymentMethods =
            paymentMethodsData
                .whereType<Map<String, dynamic>>()
                .map((item) => PaymentMethodDto.fromJson(item))
                .toList();
      } catch (e) {
        debugPrint('Error parsing paymentMethods: $e');
        paymentMethods = [];
      }
    }

    return CheckoutPaymentMethodDto(
      paymentMethods: paymentMethods,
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
    // Always include bankTransferDownloadId (0 for non-bank-transfer methods)
    // As per API requirement, it should be included in all requests
    return {
      'paymentMethodSystemName': paymentMethodSystemName,
      'useRewardPoints': useRewardPoints,
      'bankTransferDownloadId': bankTransferDownloadId ?? 0,
    };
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

// Upload Document Response DTO
class UploadDocumentResponseDto {
  const UploadDocumentResponseDto({
    required this.success,
    this.message,
    this.downloadId,
    this.downloadGuid,
    this.downloadUrl,
  });

  final bool success;
  final String? message;
  final int? downloadId;
  final String? downloadGuid;
  final String? downloadUrl;

  factory UploadDocumentResponseDto.fromJson(Map<String, dynamic> json) {
    return UploadDocumentResponseDto(
      success: _bool(json['Success'] ?? json['success']),
      message: _string(json['Message'] ?? json['message']),
      downloadId:
          (() {
            final downloadIdData = json['DownloadId'] ?? json['downloadId'];
            if (downloadIdData == null) return null;
            return _int(downloadIdData);
          })(),
      downloadGuid: _string(json['DownloadGuid'] ?? json['downloadGuid']),
      downloadUrl: _string(json['DownloadUrl'] ?? json['downloadUrl']),
    );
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
      orderId:
          (() {
            final orderIdData = json['OrderId'] ?? json['orderId'];
            if (orderIdData == null) return null;
            return _int(orderIdData);
          })(),
      redirectUrl: _string(json['RedirectUrl'] ?? json['redirectUrl']),
    );
  }
}
