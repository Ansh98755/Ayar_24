import 'dart:io';

import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deliveryDelegateRepositoryProvider =
    Provider<DeliveryDelegateRepository>((ref) {
  return DeliveryDelegateRepository(ref);
});

class DeliveryDelegateRepository {
  DeliveryDelegateRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  String _formatPhone(String raw, String dialCode) {
    final trimmed = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final normalizedDialCode = dialCode.replaceAll(RegExp(r'[^0-9]'), '');
    final code = normalizedDialCode.isEmpty ? '965' : normalizedDialCode;
    return '$code:$trimmed';
  }

  Future<List<DeliveryDelegate>> getDelegates() async {
    final response = await _dio.get('/api/app/Customer/DeliveryDelegates');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final parsed = DeliveryDelegateListResponse.fromJson(data);
      if (parsed.success) return parsed.data;
      throw Exception(parsed.message ?? 'Failed to load delegates');
    }
    throw const FormatException('Unexpected response for delegates list');
  }

  Future<DeliveryDelegate> addDelegate({
    required String fullName,
    required String phone,
    String dialCode = '965',
    String? downloadGuid,
  }) async {
    final formattedPhone = _formatPhone(phone, dialCode);
    final payload = {
      'id': 0,
      'fullName': fullName,
      'phone': formattedPhone,
      if (downloadGuid != null && downloadGuid.isNotEmpty)
        'downloadGuid': downloadGuid,
    };
    
    debugPrint('[DeliveryDelegateRepository] Adding delegate');
    debugPrint('[DeliveryDelegateRepository] Endpoint: /api/app/Customer/DeliveryDelegateAdd');
    debugPrint('[DeliveryDelegateRepository] Payload: $payload');
    
    final response = await _dio.post(
      '/api/app/Customer/DeliveryDelegateAdd',
      data: payload,
    );
    
    debugPrint('[DeliveryDelegateRepository] Add delegate response status: ${response.statusCode}');
    debugPrint('[DeliveryDelegateRepository] Add delegate response data: ${response.data}');
    
    return _parseSingle(response.data, 'Failed to add delegate');
  }

  Future<DeliveryDelegate> updateDelegate({
    required int id,
    required String fullName,
    required String phone,
    String dialCode = '965',
    String? downloadGuid,
  }) async {
    final payload = {
      'Id': id,
      'FullName': fullName,
      'Phone': _formatPhone(phone, dialCode),
      if (downloadGuid != null && downloadGuid.isNotEmpty)
        'DownloadGuid': downloadGuid,
    };
    final response = await _dio.put(
      '/api/app/Customer/DeliveryDelegateEdit',
      data: payload,
    );
    return _parseSingle(response.data, 'Failed to update delegate');
  }

  Future<void> deleteDelegate(int id) async {
    final response = await _dio.delete(
      '/api/app/Customer/DeliveryDelegateDelete/$id',
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      if (success) return;
      final message =
          (data['message'] ?? data['Message']) as String? ??
          'Failed to delete delegate';
      throw Exception(message);
    }
    throw const FormatException('Unexpected response for delete delegate');
  }

  Future<DelegateFileUploadResponse> uploadDocument(File file) async {
    debugPrint('[DeliveryDelegateRepository] Uploading document: ${file.path}');
    final fileName = file.path.split('/').last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });
    
    debugPrint('[DeliveryDelegateRepository] Upload endpoint: /api/app/Customer/UploadDeliveryDelegateFile');
    final response = await _dio.post(
      '/api/app/Customer/UploadDeliveryDelegateFile',
      data: formData,
    );
    
    debugPrint('[DeliveryDelegateRepository] Upload response status: ${response.statusCode}');
    debugPrint('[DeliveryDelegateRepository] Upload response data: ${response.data}');
    
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final parsed = DelegateFileUploadResponse.fromJson(data);
      if (!parsed.success) {
        debugPrint('[DeliveryDelegateRepository] Upload failed: ${parsed.message}');
        throw Exception(parsed.message ?? 'Failed to upload document');
      }
      debugPrint('[DeliveryDelegateRepository] Upload successful - DownloadGuid: ${parsed.downloadGuid}, DownloadUrl: ${parsed.downloadUrl}');
      return parsed;
    }
    throw const FormatException('Unexpected response for upload');
  }

  DeliveryDelegate _parseSingle(dynamic data, String fallback) {
    if (data is Map<String, dynamic>) {
      final parsed = DeliveryDelegateResponse.fromJson(data);
      if (parsed.success && parsed.data != null) return parsed.data!;
      throw Exception(parsed.message ?? fallback);
    }
    throw FormatException(fallback);
  }
}
