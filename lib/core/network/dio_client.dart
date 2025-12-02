import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_logger.dart';
import 'auth_token_interceptor.dart';

/// Base URL for the Ayar backend.
/// Override at build time with:
/// `--dart-define=AYAR_API_BASE_URL=https://your-api-host`
const String _defaultBaseUrl = String.fromEnvironment(
  'AYAR_API_BASE_URL',
  defaultValue: 'https://qaayar24gold.consulttechies.com',
);

/// Shared [Dio] instance configured with base URL and JSON headers.
///
/// Repositories should use this via `ref.read(dioProvider)` instead of
/// creating their own HTTP clients.
final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: _defaultBaseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: const {'Content-Type': 'application/json'},
  );
  final dio = Dio(options);

  // Project-wide logging for all API calls.
  dio.interceptors.add(ApiLoggerInterceptor());
  // Attach auth token (if available) to every request.
  dio.interceptors.add(ref.read(authTokenInterceptorProvider));

  return dio;
});
