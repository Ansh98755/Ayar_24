class CustomerInfo {
  const CustomerInfo({
    this.email,
    this.username,
    this.firstName,
    this.lastName,
    this.gender,
    this.phone,
    this.company,
    this.streetAddress,
    this.streetAddress2,
    this.zipPostalCode,
    this.city,
    this.county,
    this.countryId,
    this.stateProvinceId,
    this.fax,
    this.timeZoneId,
    this.vatNumber,
    this.civilId,
    this.civilIdDownloadUrl,
    this.pictureUrl,
    this.dateOfBirth,
    this.newsletter = false,
    this.tier1Verified = false,
    this.tier2Verified = false,
    this.tier3Approved = false,
  });

  final String? email;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final String? phone;
  final String? company;
  final String? streetAddress;
  final String? streetAddress2;
  final String? zipPostalCode;
  final String? city;
  final String? county;
  final int? countryId;
  final int? stateProvinceId;
  final String? fax;
  final String? timeZoneId;
  final String? vatNumber;
  final String? civilId;
  final String? civilIdDownloadUrl;
  final String? pictureUrl;
  final DateTime? dateOfBirth;
  final bool newsletter;
  final bool tier1Verified;
  final bool tier2Verified;
  final bool tier3Approved;

  String get fullName {
    final name = '${(firstName ?? '').trim()} ${(lastName ?? '').trim()}'.trim();
    if (name.isNotEmpty) return name;
    if (username != null && username!.isNotEmpty) return username!;
    if (email != null && email!.isNotEmpty) return email!;
    if (phone != null && phone!.isNotEmpty) return phone!;
    return 'Ayar Customer';
  }

  String get verificationLabel {
    if (tier3Approved) return 'Tier 3 Approved';
    if (tier2Verified) return 'Tier 2 Verified';
    if (tier1Verified) return 'Tier 1 Verified';
    return 'Verification Pending';
  }

  factory CustomerInfo.fromJson(Map<String, dynamic> json) {
    String? readString(String key) {
      final value = json[key] ?? json[_pascal(key)];
      if (value == null) return null;
      return value.toString();
    }

    int? readInt(String key) {
      final value = json[key] ?? json[_pascal(key)];
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    bool readBool(String key) {
      final value = json[key] ?? json[_pascal(key)];
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) return value.toLowerCase() == 'true';
      return false;
    }

    DateTime? dob;
    final day = readInt('dateOfBirthDay');
    final month = readInt('dateOfBirthMonth');
    final year = readInt('dateOfBirthYear');
    if (day != null && month != null && year != null) {
      final paddedDay = day.toString().padLeft(2, '0');
      final paddedMonth = month.toString().padLeft(2, '0');
      dob = DateTime.tryParse('$year-$paddedMonth-$paddedDay');
    }

    // Handle CivilIdDownloadUrl explicitly (API uses PascalCase)
    String? civilIdDownloadUrl;
    if (json['CivilIdDownloadUrl'] != null) {
      civilIdDownloadUrl = json['CivilIdDownloadUrl'].toString();
    } else if (json['civilIdDownloadUrl'] != null) {
      civilIdDownloadUrl = json['civilIdDownloadUrl'].toString();
    }

    return CustomerInfo(
      email: readString('email'),
      username: readString('username'),
      firstName: readString('firstName'),
      lastName: readString('lastName'),
      gender: readString('gender'),
      phone: readString('phone'),
      company: readString('company'),
      streetAddress: readString('streetAddress'),
      streetAddress2: readString('streetAddress2'),
      zipPostalCode: readString('zipPostalCode'),
      city: readString('city'),
      county: readString('county'),
      countryId: readInt('countryId'),
      stateProvinceId: readInt('stateProvinceId'),
      fax: readString('fax'),
      timeZoneId: readString('timeZoneId'),
      vatNumber: readString('vatNumber'),
      civilId: readString('civilId'),
      civilIdDownloadUrl: civilIdDownloadUrl,
      pictureUrl: readString('pictureUrl'),
      dateOfBirth: dob,
      newsletter: readBool('newsletter'),
      tier1Verified: readBool('tier1Verified'),
      tier2Verified: readBool('tier2Verified'),
      tier3Approved: readBool('tier3Approved'),
    );
  }
}

String _pascal(String key) {
  if (key.isEmpty) return key;
  return key[0].toUpperCase() + key.substring(1);
}

class CustomerInfoUpdateRequest {
  const CustomerInfoUpdateRequest({
    this.fullName,
    this.email,
    this.username,
    this.firstName,
    this.lastName,
    this.gender,
    this.dateOfBirthDay,
    this.dateOfBirthMonth,
    this.dateOfBirthYear,
    this.company,
    this.streetAddress,
    this.streetAddress2,
    this.zipPostalCode,
    this.city,
    this.county,
    this.countryId,
    this.stateProvinceId,
    this.phone,
    this.fax,
    this.newsletter,
    this.timeZoneId,
    this.vatNumber,
    this.civilId,
  });

  final String? fullName;
  final String? email;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final int? dateOfBirthDay;
  final int? dateOfBirthMonth;
  final int? dateOfBirthYear;
  final String? company;
  final String? streetAddress;
  final String? streetAddress2;
  final String? zipPostalCode;
  final String? city;
  final String? county;
  final int? countryId;
  final int? stateProvinceId;
  final String? phone;
  final String? fax;
  final bool? newsletter;
  final String? timeZoneId;
  final String? vatNumber;
  final String? civilId;

  Map<String, dynamic> toJson() {
    return {
      'FullName': fullName,
      'Email': email,
      'Username': username,
      'FirstName': firstName,
      'LastName': lastName,
      'Gender': gender,
      'DateOfBirthDay': dateOfBirthDay,
      'DateOfBirthMonth': dateOfBirthMonth,
      'DateOfBirthYear': dateOfBirthYear,
      'Company': company,
      'StreetAddress': streetAddress,
      'StreetAddress2': streetAddress2,
      'ZipPostalCode': zipPostalCode,
      'City': city,
      'County': county,
      'CountryId': countryId,
      'StateProvinceId': stateProvinceId,
      'Phone': phone,
      'Fax': fax,
      'Newsletter': newsletter,
      'TimeZoneId': timeZoneId,
      'VatNumber': vatNumber,
      'CivilId': civilId,
    }..removeWhere((_, value) => value == null);
  }
}
