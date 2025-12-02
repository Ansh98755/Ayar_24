import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/auth/model/auth_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Handles all authentication-related API calls.
class AuthRepository {
  AuthRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Sends OTP to the given phone number using the provided country dial code.
  ///
  /// The backend expects `Phone` in the format `countryCode:number`,
  /// e.g. `965:99310864`.
  Future<SendOtpResponse> sendOtp(
    String phoneNumber, {
    String dialCode = '965',
  }) async {
    final payload = {'Phone': _formatPhone(phoneNumber, dialCode)};
    try {
      final response = await _dio.post(ApiEndpoints.sendOtp, data: payload);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final dto = SendOtpResponse.fromJson(data);
        if (!dto.success) {
          throw ApiException(
            dto.message.isEmpty ? 'OTP send failed' : dto.message,
          );
        }
        return dto;
      }
      throw const ApiException('Unexpected response from SendOTP');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to send OTP');
    }
  }

  /// Verifies OTP and returns a JWT token on success.
  ///
  /// This uses the `VerifyOTP` endpoint described in the Postman collection.
  Future<AuthTokenResponse> verifyOtp({
    required String phoneNumber,
    required String otp,
    String dialCode = '965',
  }) async {
    final payload = {'Phone': _formatPhone(phoneNumber, dialCode), 'Otp': otp};
    try {
      final response = await _dio.post(ApiEndpoints.verifyOtp, data: payload);
      final data = response.data;
      debugPrint('[AuthRepository] Login API response: $data');
      if (data is Map<String, dynamic>) {
        final dto = AuthTokenResponse.fromJson(data);
        if (!dto.success || dto.token.isEmpty) {
          throw ApiException(
            dto.message.isEmpty ? 'OTP verification failed' : dto.message,
          );
        }
        return dto;
      }
      throw const ApiException('Unexpected response from VerifyOTP');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to verify OTP');
    }
  }

  /// Alternative login endpoint using phone + OTP.
  ///
  /// Not currently used by the flow, but available if needed.
  Future<AuthTokenResponse> login({
    required String phoneNumber,
    required String otp,
    String dialCode = '965',
  }) async {
    final payload = {'Phone': _formatPhone(phoneNumber, dialCode), 'Otp': otp};
    try {
      final response = await _dio.post(ApiEndpoints.login, data: payload);
      final data = response.data;
      debugPrint('[AuthRepository] Login API response: $data');
      if (data is Map<String, dynamic>) {
        final dto = AuthTokenResponse.fromJson(data);
        if (!dto.success || dto.token.isEmpty) {
          throw ApiException(
            dto.message.isEmpty ? 'Login failed' : dto.message,
          );
        }
        return dto;
      }
      throw const ApiException('Unexpected response from Login');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Login failed');
    }
  }

  /// Validates an existing JWT token.
  ///
  /// The backend returns `{ "valid": bool, "customerId": int }`.
  Future<ValidateTokenResponse> validateToken(String token) async {
    final payload = {'Token': token};
    try {
      final response = await _dio.post(
        ApiEndpoints.validateToken,
        data: payload,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return ValidateTokenResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response from ValidateToken');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to validate token');
    }
  }

  /// Fetches the current authenticated customer profile.
  ///
  /// Requires a valid JWT token in the Authorization header.
  Future<AuthCustomer> getCurrentCustomer(String token) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.currentCustomer,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return AuthCustomer.fromJson(data);
      }
      throw const ApiException('Unexpected response for CurrentCustomer');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load current customer');
    }
  }

  String _formatPhone(String raw, String dialCode) {
    final trimmed = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final normalizedDialCode = dialCode.replaceAll(RegExp(r'[^0-9]'), '');
    final code = normalizedDialCode.isEmpty ? '965' : normalizedDialCode;
    return '$code:$trimmed';
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref),
);
