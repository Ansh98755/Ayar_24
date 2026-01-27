class StaticPagesResponse {
  StaticPagesResponse({
    required this.privacyInfo,
    required this.termsAndConditions,
    required this.aboutUs,
  });

  final String privacyInfo;
  final String termsAndConditions;
  final String aboutUs;

  factory StaticPagesResponse.fromJson(Map<String, dynamic> json) {
    return StaticPagesResponse(
      privacyInfo: json['PrivacyInfo'] as String? ?? '',
      termsAndConditions: json['TermsAndConditions'] as String? ?? '',
      aboutUs: json['AboutUs'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'PrivacyInfo': privacyInfo,
      'TermsAndConditions': termsAndConditions,
      'AboutUs': aboutUs,
    };
  }
}
