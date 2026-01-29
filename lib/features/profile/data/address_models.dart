class CustomerAddress {
  const CustomerAddress({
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

  String get displayName {
    final name =
        '${(firstName ?? '').trim()} ${(lastName ?? '').trim()}'.trim();
    if (name.isNotEmpty) return name;
    if (email?.isNotEmpty == true) return email!;
    return 'My Address';
  }

  String get displayPhone => phoneNumber ?? 'Not provided';

  List<String> get displayLines {
    final lines = <String>[];
    if (address1?.isNotEmpty == true) lines.add(address1!);
    if (address2?.isNotEmpty == true) lines.add(address2!);
    if (city?.isNotEmpty == true || county?.isNotEmpty == true) {
      final cityCounty = [
        if (city?.isNotEmpty == true) city,
        if (county?.isNotEmpty == true) county,
      ].whereType<String>().join(', ');
      if (cityCounty.isNotEmpty) lines.add(cityCounty);
    }
    if (zipPostalCode?.isNotEmpty == true) {
      lines.add('Zip/Postal: $zipPostalCode');
    }
    if (addressLine?.isNotEmpty == true && lines.isEmpty) {
      lines.add(addressLine!);
    }
    return lines.isEmpty ? const ['No address details'] : lines;
  }

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    String? readString(String key) {
      final value = json[key] ?? json[_pascal(key)];
      return value?.toString();
    }

    int? readInt(String key) {
      final value = json[key] ?? json[_pascal(key)];
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    return CustomerAddress(
      id: (json['id'] as num? ?? json['Id'] as num? ?? 0).toInt(),
      firstName: readString('firstName'),
      lastName: readString('lastName'),
      email: readString('email'),
      company: readString('company'),
      countryId: readInt('countryId'),
      countryName: readString('countryName'),
      stateProvinceId: readInt('stateProvinceId'),
      stateProvinceName: readString('stateProvinceName'),
      county: readString('county'),
      city: readString('city'),
      address1: readString('address1'),
      address2: readString('address2'),
      zipPostalCode: readString('zipPostalCode'),
      phoneNumber: readString('phoneNumber'),
      faxNumber: readString('faxNumber'),
      addressLine: readString('addressLine'),
    );
  }
}

class AddressRequest {
  const AddressRequest({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.company,
    this.countryId,
    this.stateProvinceId,
    this.county,
    this.city,
    this.address1,
    this.address2,
    this.zipPostalCode,
    this.phoneNumber,
    this.faxNumber,
  });

  final int? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? company;
  final int? countryId;
  final int? stateProvinceId;
  final String? county;
  final String? city;
  final String? address1;
  final String? address2;
  final String? zipPostalCode;
  final String? phoneNumber;
  final String? faxNumber;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    // Use camelCase to match API request body structure
    json['id'] = id ?? 0;
    if (firstName != null) json['firstName'] = firstName;
    if (lastName != null) json['lastName'] = lastName;
    if (email != null) json['email'] = email;
    if (company != null) json['company'] = company;
    if (countryId != null) json['countryId'] = countryId;
    if (stateProvinceId != null) json['stateProvinceId'] = stateProvinceId;
    if (county != null) json['county'] = county;
    if (city != null) json['city'] = city;
    if (address1 != null) json['address1'] = address1;
    if (address2 != null) json['address2'] = address2;
    if (zipPostalCode != null) json['zipPostalCode'] = zipPostalCode;
    if (phoneNumber != null) json['phoneNumber'] = phoneNumber;
    if (faxNumber != null) json['faxNumber'] = faxNumber;

    return json;
  }
}

String _pascal(String key) {
  if (key.isEmpty) return key;
  return key[0].toUpperCase() + key.substring(1);
}
