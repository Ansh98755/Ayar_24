import 'dart:io';

import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:dio/dio.dart';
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
      final response = await _dio.post(
        '/api/app/customer/SendEmailOTP',
        data: {'Email': email},
        options: _withToken(token),
      );
      return KycGenericResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to send email OTP: $e');
    }
  }

  Future<KycGenericResponse> verifyEmailOtp(String token, String otp) async {
    try {
      final response = await _dio.post(
        '/api/app/customer/VerifyEmailOTP',
        data: {'Otp': otp},
        options: _withToken(token),
      );
      return KycGenericResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to verify email OTP: $e');
    }
  }

  Future<UploadCivilIdResponse> uploadCivilId(String token, File file, String civilIdNumber) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'civilId': civilIdNumber,
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await _dio.post(
        '/api/app/customer/UploadCivilId',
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
