import 'dart:convert';

import 'package:dio/dio.dart';

/// Simple console logger for all API traffic.
///
/// Logs request method, URL, headers and body, plus response status, body and
/// duration. Some sensitive values (e.g., Authorization header) are masked.
class ApiLoggerInterceptor extends Interceptor {
  static const _reset = '\x1B[0m';
  static const _cyan = '\x1B[36m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _red = '\x1B[31m';
  static const _magenta = '\x1B[35m';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['startTime'] = DateTime.now();

    final method = options.method.toUpperCase();
    final uri = options.uri.toString();

    // Request line
    // ignore: avoid_print
    print('$_cyan[API REQUEST] $method $uri$_reset');

    // Headers with light redaction
    final headers = Map<String, dynamic>.from(options.headers);
    if (headers.containsKey('Authorization')) {
      headers['Authorization'] = '***';
    }
    // ignore: avoid_print
    print('$_magenta  Headers: ${_stringify(headers)}$_reset');

    if (options.data != null) {
      // ignore: avoid_print
      print('$_yellow  Body: ${_stringify(options.data)}$_reset');
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final start = response.requestOptions.extra['startTime'] as DateTime?;
    final elapsed =
        start != null ? DateTime.now().difference(start).inMilliseconds : null;

    final uri = response.requestOptions.uri.toString();
    final status = response.statusCode ?? 0;

    final color = status >= 200 && status < 300 ? _green : _yellow;
    final timing = elapsed != null ? ' (${elapsed}ms)' : '';

    // ignore: avoid_print
    print('$color[API RESPONSE] $status $uri$timing$_reset');

    // ignore: avoid_print
    print('$_green  Data: ${_stringify(response.data)}$_reset');

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final uri = err.requestOptions.uri.toString();
    final status = err.response?.statusCode;
    final code = status != null ? status.toString() : 'ERR';

    // ignore: avoid_print
    print('$_red[API ERROR] $code $uri$_reset');
    // ignore: avoid_print
    print('$_red  Message: ${err.message}$_reset');

    if (err.response?.data != null) {
      // ignore: avoid_print
      print('$_red  Data: ${_stringify(err.response!.data)}$_reset');
    }

    super.onError(err, handler);
  }

  static String _stringify(dynamic value) {
    try {
      if (value == null) return 'null';
      if (value is String) return value;
      if (value is Map || value is List) {
        return const JsonEncoder.withIndent('  ').convert(value);
      }
      return value.toString();
    } catch (_) {
      return value.toString();
    }
  }
}
