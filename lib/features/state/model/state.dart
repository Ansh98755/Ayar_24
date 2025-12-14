class State {
  const State({
    required this.id,
    required this.name,
    required this.countryId,
    this.abbreviation,
  });

  final int id;
  final String name;
  final int countryId;
  final String? abbreviation;

  factory State.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['Id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

    final rawCountryId = json['countryId'] ?? json['CountryId'];
    final countryId =
        rawCountryId is int
            ? rawCountryId
            : (rawCountryId is num
                ? rawCountryId.toInt()
                : int.tryParse('$rawCountryId') ?? 0);

    return State(
      id: id,
      name: (json['name'] ?? json['Name'] ?? '') as String,
      countryId: countryId,
      abbreviation: json['abbreviation'] ?? json['Abbreviation'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is State && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => name;
}
