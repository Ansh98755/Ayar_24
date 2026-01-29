class KycStatusResponse {
  final bool success;
  final KycStatusData? data;

  KycStatusResponse({required this.success, this.data});

  factory KycStatusResponse.fromJson(Map<String, dynamic> json) {
    return KycStatusResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? KycStatusData.fromJson(json['data']) : null,
    );
  }
}

class KycStatusData {
  final bool tier1Verified;
  final bool tier2Verified;
  final bool tier3Requested;
  final bool tier3Approved;
  final String? civilId;
  final String? phone;
  final String? email;
  final String? civilIdFileName;
  final String? civilIdDownloadId;
  final String? civilIdDownloadUrl;

  KycStatusData({
    required this.tier1Verified,
    required this.tier2Verified,
    required this.tier3Requested,
    required this.tier3Approved,
    this.civilId,
    this.phone,
    this.email,
    this.civilIdFileName,
    this.civilIdDownloadId,
    this.civilIdDownloadUrl,
  });

  factory KycStatusData.fromJson(Map<String, dynamic> json) {
    return KycStatusData(
      tier1Verified: json['Tier1Verified'] ?? false,
      tier2Verified: json['Tier2Verified'] ?? false,
      tier3Requested: json['Tier3Requested'] ?? false,
      tier3Approved: json['Tier3Approved'] ?? false,
      civilId: json['CivilId'],
      phone: json['Phone'],
      email: json['Email'],
      civilIdFileName: json['CivilIdFileName'],
      civilIdDownloadId: json['CivilIdDownloadId']?.toString(),
      civilIdDownloadUrl: json['CivilIdDownloadUrl'],
    );
  }

  bool get isVerified => tier1Verified && tier2Verified;
}

class KycGenericResponse {
  final bool success;
  final String? message;

  KycGenericResponse({required this.success, this.message});

  factory KycGenericResponse.fromJson(Map<String, dynamic> json) {
    final rawMessage = json['message'];
    return KycGenericResponse(
      success: json['success'] ?? false,
      message: _parseMessage(rawMessage),
    );
  }

  static String? _parseMessage(Object? rawMessage) {
    if (rawMessage == null) return null;
    if (rawMessage is String) return rawMessage;
    if (rawMessage is Map) {
      final result = rawMessage['Result'] ?? rawMessage['result'];
      if (result is String && result.isNotEmpty) {
        return result;
      }
      return rawMessage.toString();
    }
    return rawMessage.toString();
  }
}

class UploadCivilIdResponse {
  final bool success;
  final String? message;
  final int? downloadId;
  final String? downloadUrl;

  UploadCivilIdResponse({
    required this.success,
    this.message,
    this.downloadId,
    this.downloadUrl,
  });

  factory UploadCivilIdResponse.fromJson(Map<String, dynamic> json) {
    return UploadCivilIdResponse(
      success: json['success'] ?? false,
      message: json['message'],
      downloadId: json['downloadId'],
      downloadUrl: json['downloadUrl'],
    );
  }
}
