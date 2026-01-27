import 'dart:convert';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Helper to decode JWT token and check expiration
class JwtHelper {
  static Map<String, dynamic>? decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      
      // Decode the payload (second part)
      final payload = parts[1];
      // Add padding if needed
      final normalizedPayload = base64.normalize(payload);
      final decoded = utf8.decode(base64.decode(normalizedPayload));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('[JWT_HELPER] Error decoding token: $e');
      return null;
    }
  }
  
  static bool isExpired(String token) {
    final payload = decodePayload(token);
    if (payload == null) return true;
    
    final exp = payload['exp'];
    if (exp == null) return false; // No expiration claim
    
    final expirationTime = exp is int ? exp : (exp as num).toInt();
    final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    final isExpired = currentTime >= expirationTime;
    if (isExpired) {
      debugPrint('[JWT_HELPER] Token expired. Current: $currentTime, Expires: $expirationTime');
    }
    return isExpired;
  }
}

/// Attaches the stored auth token to outgoing requests if not already present.
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor(this._ref);

  final Ref _ref;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Read token dynamically each time the request is made
    try {
      final isAyar24Accounts = options.path.contains('CompanyBankAccounts');
      final prefix = isAyar24Accounts ? '[AYAR24_ACCOUNTS]' : '[AUTH_TOKEN_INTERCEPTOR]';
      
      debugPrint('$prefix Processing request: ${options.method} ${options.path}');
      final session = _ref.read(appSessionControllerProvider);
      debugPrint('$prefix Session state: isLoading=${session.isLoading}, hasValue=${session.hasValue}, hasError=${session.hasError}');
      
      final sessionData = session.valueOrNull;
      debugPrint('$prefix Session data: loggedIn=${sessionData?.loggedIn}, hasToken=${sessionData?.authToken != null && sessionData!.authToken!.isNotEmpty}');
      
      if (sessionData?.authToken != null) {
        final token = sessionData!.authToken!;
        debugPrint('$prefix Token length: ${token.length}');
        debugPrint('$prefix Token preview: ${token.substring(0, token.length > 50 ? 50 : token.length)}...');
        
        // Check if token is expired
        if (JwtHelper.isExpired(token)) {
          debugPrint('$prefix WARNING: Token appears to be expired!');
          final payload = JwtHelper.decodePayload(token);
          if (payload != null) {
            debugPrint('$prefix Token payload: CustomerId=${payload['CustomerId']}, exp=${payload['exp']}, iat=${payload['iat']}');
          }
        } else {
          final payload = JwtHelper.decodePayload(token);
          if (payload != null) {
            final roles = payload['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];
            debugPrint('$prefix Token valid. CustomerId=${payload['CustomerId']}, exp=${payload['exp']}, roles=$roles');
            if (isAyar24Accounts) {
              debugPrint('$prefix Full token payload for debugging: $payload');
            }
          }
        }
      }
      
      final hasAuthHeader =
          options.headers.keys.any((key) => key.toLowerCase() == 'authorization');
      debugPrint('$prefix Already has Authorization header: $hasAuthHeader');
      
      if (sessionData?.loggedIn == true && 
          sessionData?.authToken != null && 
          sessionData!.authToken!.isNotEmpty) {
        if (!hasAuthHeader) {
          final token = 'Bearer ${sessionData.authToken}';
          options.headers['Authorization'] = token;
          debugPrint('$prefix ✅ Added Authorization header with token length: ${token.length}');
          debugPrint('$prefix Authorization header preview: ${token.substring(0, token.length > 80 ? 80 : token.length)}...');
          if (isAyar24Accounts) {
            debugPrint('$prefix Full Authorization header value: Bearer ${sessionData.authToken}');
          }
        } else {
          debugPrint('$prefix Authorization header already present, not adding');
          if (isAyar24Accounts) {
            debugPrint('$prefix Existing Authorization header: ${options.headers['Authorization']?.toString().substring(0, 80)}...');
          }
        }
      } else {
        debugPrint('$prefix ❌ Not adding token - loggedIn=${sessionData?.loggedIn}, token=${sessionData?.authToken != null && sessionData!.authToken!.isNotEmpty}');
        if (isAyar24Accounts) {
          debugPrint('$prefix ⚠️ CRITICAL: No token available for CompanyBankAccounts request!');
        }
      }
      
      debugPrint('$prefix Final headers: ${options.headers.keys.toList()}');
      if (isAyar24Accounts) {
        debugPrint('$prefix Final Authorization header present: ${options.headers.containsKey('Authorization')}');
        if (options.headers.containsKey('Authorization')) {
          final authHeader = options.headers['Authorization'] as String?;
          debugPrint('$prefix Authorization header length: ${authHeader?.length ?? 0}');
          debugPrint('$prefix Authorization header starts with Bearer: ${authHeader?.startsWith('Bearer ') ?? false}');
        }
      }
    } catch (e, stackTrace) {
      debugPrint('[AUTH_TOKEN_INTERCEPTOR] Error reading session: $e');
      debugPrint('[AUTH_TOKEN_INTERCEPTOR] Stack trace: $stackTrace');
    }
    super.onRequest(options, handler);
  }
}

final authTokenInterceptorProvider = Provider<Interceptor>((ref) {
  return AuthTokenInterceptor(ref);
});
