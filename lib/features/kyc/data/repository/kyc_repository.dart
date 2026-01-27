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
        name.isEmpty
            ? '*'
            : (name.length == 1 ? name : name.substring(0, 2));
    return '$visible***@$domain';
  }

  Future<KycStatusResponse> getKycStatus(String token) async {
    try {
      final response = await _dio.get(
        '/api/app/customer/GetKYCStatus',
        options: _withToken(token),
      );
      return KycStatusResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get KYC status: $e');
    }
  }

  Future<KycGenericResponse> sendEmailOtp(String token, String email) async {
    try {
      debugPrint('[KYC SEND EMAIL OTP] Request started');
      debugPrint(
        '[KYC SEND EMAIL OTP] Token present: ${token.isNotEmpty}',
      );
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
      debugPrint(
        '[KYC VERIFY EMAIL OTP] Token present: ${token.isNotEmpty}',
      );
      debugPrint('[KYC VERIFY EMAIL OTP] Email: ${_maskEmail(email)}');
      debugPrint(
        '[KYC VERIFY EMAIL OTP] OTP length: ${otp.trim().length}',
      );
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

  Future<UploadCivilIdResponse> uploadCivilId(
    String token,
    File file,
    String civilIdNumber,
  ) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
      });
      final url = ApiEndpoints.uploadCivilId(civilIdNumber.trim());
      final response = await _dio.post(
        url,
        data: formData,
        options: _withToken(token),
      );
      return UploadCivilIdResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to upload Civil ID: $e');
    }
  }
  
  Future<KycGenericResponse> verifyCivilId(String token, String civilIdNumber) async {
      try {
        final response = await _dio.post(
          '/api/app/customer/VerifyCivilId',
          data: {'CivilId': civilIdNumber},
          options: _withToken(token),
        );
        return KycGenericResponse.fromJson(response.data);
      } catch (e) {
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
