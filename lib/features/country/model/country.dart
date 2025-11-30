class Country {
  const Country({
    required this.id,
    required this.name,
    required this.iso,
    required this.dialCode,
  });

  final int id;
  final String name;
  final String iso;
  final String dialCode;

  String get displayDialCode =>
      dialCode.startsWith('+') ? dialCode : '+$dialCode';

  String get normalizedDialCode => dialCode.replaceAll('+', '');

  factory Country.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['Id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    final rawDial = json['dialCode'] ?? json['DialCode'] ?? '';
    final dialCode =
        rawDial is num ? rawDial.toString() : (rawDial as String? ?? '');
    return Country(
      id: id,
      name: (json['name'] ?? json['Name'] ?? '') as String,
      iso: (json['iso'] ?? json['Iso'] ?? '') as String,
      dialCode: dialCode,
    );
  }

  static const Country fallback = Country(
    id: 121,
    name: 'Kuwait',
    iso: 'KW',
    dialCode: '965',
  );
}
