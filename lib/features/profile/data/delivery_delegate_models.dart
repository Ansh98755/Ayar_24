class DeliveryDelegate {
  const DeliveryDelegate({
    required this.id,
    required this.customerId,
    required this.fullName,
    required this.phone,
    this.identificationDocumentUrl,
  });

  final int id;
  final int customerId;
  final String fullName;
  final String phone;
  final String? identificationDocumentUrl;

  factory DeliveryDelegate.fromJson(Map<String, dynamic> json) {
    return DeliveryDelegate(
      id: (json['Id'] as num?)?.toInt() ?? 0,
      customerId: (json['CustomerId'] as num?)?.toInt() ?? 0,
      fullName: json['FullName'] as String? ?? '',
      phone: json['Phone'] as String? ?? '',
      identificationDocumentUrl:
          json['IdentificationDocumentUrl'] as String? ??
          json['IdentificationDocumentURL'] as String?,
    );
  }
}

class DeliveryDelegateListResponse {
  const DeliveryDelegateListResponse({
    required this.success,
    required this.data,
    this.message,
  });

  final bool success;
  final List<DeliveryDelegate> data;
  final String? message;

  factory DeliveryDelegateListResponse.fromJson(Map<String, dynamic> json) {
    final items = json['data'];
    return DeliveryDelegateListResponse(
      success: json['success'] as bool? ?? false,
      message:
          (json['message'] ?? json['Message']) != null
              ? (json['message'] ?? json['Message']) as String
              : null,
      data:
          items is List
              ? items
                  .whereType<Map<String, dynamic>>()
                  .map(DeliveryDelegate.fromJson)
                  .toList(growable: false)
              : const <DeliveryDelegate>[],
    );
  }
}

class DeliveryDelegateResponse {
  const DeliveryDelegateResponse({
    required this.success,
    required this.data,
    this.message,
  });

  final bool success;
  final DeliveryDelegate? data;
  final String? message;

  factory DeliveryDelegateResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'];
    return DeliveryDelegateResponse(
      success: json['success'] as bool? ?? false,
      message:
          (json['message'] ?? json['Message']) != null
              ? (json['message'] ?? json['Message']) as String
              : null,
      data:
          dataJson is Map<String, dynamic>
              ? DeliveryDelegate.fromJson(dataJson)
              : null,
    );
  }
}

class DelegateFileUploadResponse {
  const DelegateFileUploadResponse({
    required this.success,
    this.message,
    this.downloadUrl,
    this.downloadGuid,
  });

  final bool success;
  final String? message;
  final String? downloadUrl;
  final String? downloadGuid;

  factory DelegateFileUploadResponse.fromJson(Map<String, dynamic> json) {
    return DelegateFileUploadResponse(
      success: json['Success'] as bool? ?? json['success'] as bool? ?? false,
      message:
          (json['Message'] ?? json['message']) != null
              ? (json['Message'] ?? json['message']) as String
              : null,
      downloadUrl: json['DownloadUrl'] as String? ?? json['downloadUrl'] as String?,
      downloadGuid:
          json['DownloadGuid'] as String? ?? json['downloadGuid'] as String?,
    );
  }
}
