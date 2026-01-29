import 'dart:convert';
import 'dart:io';

import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final kycRepositoryProvider = Provider<KycRepository>((ref) {
  return KycRepository(ref);
});

class KycRepository {
  KycRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Options _withToken(String token) {
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  String _maskEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split('@');
    if (parts.length != 2) return '***';
    final name = parts[0];
    final domain = parts[1];
    final visible =
        name.isEmpty ? '*' : (name.length == 1 ? name : name.substring(0, 2));
    return '$visible***@$domain';
  }

  Future<KycStatusResponse> getKycStatus([String? token]) async {
    try {
      if (kDebugMode) {
        debugPrint('[KYC_REPO] ========== GetKYCStatus API Call ==========');
        debugPrint('[KYC_REPO] Endpoint: ${ApiEndpoints.getKycStatus}');
        debugPrint('[KYC_REPO] Method: GET');
        debugPrint('[KYC_REPO] Request: No body (GET request)');
      }

      final options = token != null ? _withToken(token) : null;
      final response = await _dio.get(
        ApiEndpoints.getKycStatus,
        options: options,
      );

      final data = response.data;
      if (kDebugMode) {
        debugPrint('[KYC_REPO] Response Status Code: ${response.statusCode}');
        debugPrint('[KYC_REPO] Complete Response Body:');
        try {
          final jsonString = const JsonEncoder.withIndent('  ').convert(data);
          debugPrint('[KYC_REPO] $jsonString');
        } catch (e) {
          debugPrint('[KYC_REPO] ${data.toString()}');
        }
      }

      final kycResponse = KycStatusResponse.fromJson(data);

      if (kDebugMode && kycResponse.data != null) {
        final kycData = kycResponse.data!;
        debugPrint('[KYC_REPO] Parsed KYC Status:');
        debugPrint('[KYC_REPO]   Success: ${kycResponse.success}');
        debugPrint('[KYC_REPO]   Tier 1 Verified: ${kycData.tier1Verified}');
        debugPrint('[KYC_REPO]   Tier 2 Verified: ${kycData.tier2Verified}');
        debugPrint('[KYC_REPO]   Tier 3 Requested: ${kycData.tier3Requested}');
        debugPrint('[KYC_REPO]   Tier 3 Approved: ${kycData.tier3Approved}');
        debugPrint('[KYC_REPO]   Civil ID: ${kycData.civilId ?? "N/A"}');
        debugPrint('[KYC_REPO]   Phone: ${kycData.phone ?? "N/A"}');
        debugPrint('[KYC_REPO]   Email: ${kycData.email ?? "N/A"}');
        debugPrint('[KYC_REPO] ===========================================');
      }

      return kycResponse;
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('[KYC_REPO] Error calling GetKYCStatus API:');
        debugPrint('[KYC_REPO]   Type: ${e.type}');
        debugPrint('[KYC_REPO]   Message: ${e.message}');
        debugPrint('[KYC_REPO]   Status Code: ${e.response?.statusCode}');
        debugPrint('[KYC_REPO]   Response Data: ${e.response?.data}');
        debugPrint('[KYC_REPO] ===========================================');
      }
      throw Exception('Failed to get KYC status: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[KYC_REPO] Unexpected error: $e');
        debugPrint('[KYC_REPO] ===========================================');
      }
      throw Exception('Failed to get KYC status: $e');
    }
  }

  Future<KycGenericResponse> sendEmailOtp(String token, String email) async {
    try {
      debugPrint('[KYC SEND EMAIL OTP] Request started');
      debugPrint('[KYC SEND EMAIL OTP] Token present: ${token.isNotEmpty}');
      debugPrint('[KYC SEND EMAIL OTP] Email: ${_maskEmail(email)}');
      debugPrint('[KYC SEND EMAIL OTP] Payload keys: [Email]');
      final response = await _dio.post(
        '/api/app/customer/SendEmailOTP',
        data: {'Email': email},
        options: _withToken(token),
      );
      debugPrint(
        '[KYC SEND EMAIL OTP] Response status: ${response.statusCode}',
      );
      debugPrint('[KYC SEND EMAIL OTP] Response data: ${response.data}');
      return KycGenericResponse.fromJson(response.data);
    } on DioException catch (e) {
      debugPrint('[KYC SEND EMAIL OTP] DioException: ${e.message}');
      debugPrint('[KYC SEND EMAIL OTP] Response: ${e.response?.data}');
      throw Exception('Failed to send email OTP: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('[KYC SEND EMAIL OTP] Unexpected error: $e');
      debugPrint('[KYC SEND EMAIL OTP] Stack trace: $stackTrace');
      throw Exception('Failed to send email OTP: $e');
    }
  }

  Future<KycGenericResponse> verifyEmailOtp(
    String token, {
    required String otp,
    required String email,
  }) async {
    try {
      debugPrint('[KYC VERIFY EMAIL OTP] Request started');
      debugPrint('[KYC VERIFY EMAIL OTP] Token present: ${token.isNotEmpty}');
      debugPrint('[KYC VERIFY EMAIL OTP] Email: ${_maskEmail(email)}');
      debugPrint('[KYC VERIFY EMAIL OTP] OTP length: ${otp.trim().length}');
      debugPrint('[KYC VERIFY EMAIL OTP] Payload keys: [otp, email]');
      final response = await _dio.post(
        '/api/app/customer/VerifyEmailOTP',
        data: {'otp': otp, 'email': email},
        options: _withToken(token),
      );
      debugPrint(
        '[KYC VERIFY EMAIL OTP] Response status: ${response.statusCode}',
      );
      debugPrint('[KYC VERIFY EMAIL OTP] Response data: ${response.data}');
      return KycGenericResponse.fromJson(response.data);
    } on DioException catch (e) {
      debugPrint('[KYC VERIFY EMAIL OTP] DioException: ${e.message}');
      debugPrint('[KYC VERIFY EMAIL OTP] Response: ${e.response?.data}');
      throw Exception('Failed to verify email OTP: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('[KYC VERIFY EMAIL OTP] Unexpected error: $e');
      debugPrint('[KYC VERIFY EMAIL OTP] Stack trace: $stackTrace');
      throw Exception('Failed to verify email OTP: $e');
    }
  }

  String _maskCivilId(String civilId) {
    final trimmed = civilId.trim();
    if (trimmed.length <= 4) return '****';
    return '***${trimmed.substring(trimmed.length - 4)}';
  }

  Future<UploadCivilIdResponse> uploadCivilId(
    String token,
    File file,
    String civilIdNumber,
  ) async {
    try {
      debugPrint('[KYC UPLOAD CIVIL ID] Request started');
      debugPrint('[KYC UPLOAD CIVIL ID] Token present: ${token.isNotEmpty}');
      debugPrint(
        '[KYC UPLOAD CIVIL ID] CivilId (masked): ${_maskCivilId(civilIdNumber)}',
      );
      final fileName = file.path.split('/').last;
      final fileExists = await file.exists();
      final fileLength = fileExists ? await file.length() : 0;
      debugPrint(
        '[KYC UPLOAD CIVIL ID] File: $fileName exists: $fileExists size: $fileLength',
      );
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
      });
      final url = ApiEndpoints.uploadCivilId(civilIdNumber.trim());
      debugPrint('[KYC UPLOAD CIVIL ID] URL: $url');
      final response = await _dio.post(
        url,
        data: formData,
        options: _withToken(token),
      );
      debugPrint(
        '[KYC UPLOAD CIVIL ID] Response status: ${response.statusCode}',
      );
      debugPrint('[KYC UPLOAD CIVIL ID] Response data: ${response.data}');
      return UploadCivilIdResponse.fromJson(response.data);
    } on DioException catch (e) {
      debugPrint('[KYC UPLOAD CIVIL ID] DioException: ${e.message}');
      debugPrint('[KYC UPLOAD CIVIL ID] Response: ${e.response?.data}');
      debugPrint('[KYC UPLOAD CIVIL ID] Error type: ${e.type}');
      throw Exception('Failed to upload Civil ID: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('[KYC UPLOAD CIVIL ID] Unexpected error: $e');
      debugPrint('[KYC UPLOAD CIVIL ID] Stack trace: $stackTrace');
      throw Exception('Failed to upload Civil ID: $e');
    }
  }

  Future<KycGenericResponse> verifyCivilId(
    String token,
    String civilIdNumber,
  ) async {
    try {
      debugPrint('[KYC VERIFY CIVIL ID] Request started');
      debugPrint('[KYC VERIFY CIVIL ID] Token present: ${token.isNotEmpty}');
      debugPrint(
        '[KYC VERIFY CIVIL ID] CivilId (masked): ${_maskCivilId(civilIdNumber)}',
      );
      final response = await _dio.post(
        '/api/app/customer/VerifyCivilId',
        data: {'CivilId': civilIdNumber},
        options: _withToken(token),
      );
      debugPrint(
        '[KYC VERIFY CIVIL ID] Response status: ${response.statusCode}',
      );
      debugPrint('[KYC VERIFY CIVIL ID] Response data: ${response.data}');
      return KycGenericResponse.fromJson(response.data);
    } on DioException catch (e) {
      debugPrint('[KYC VERIFY CIVIL ID] DioException: ${e.message}');
      debugPrint('[KYC VERIFY CIVIL ID] Response: ${e.response?.data}');
      throw Exception('Failed to verify Civil ID: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('[KYC VERIFY CIVIL ID] Unexpected error: $e');
      debugPrint('[KYC VERIFY CIVIL ID] Stack trace: $stackTrace');
      throw Exception('Failed to verify Civil ID: $e');
    }
  }

  Future<KycGenericResponse> requestTier3(String token) async {
    try {
      final response = await _dio.post(
        '/api/app/customer/RequestTier3',
        options: _withToken(token),
      );
      return KycGenericResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to request Tier 3: $e');
    }
  }
}
