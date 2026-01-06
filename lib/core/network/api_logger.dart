import 'dart:convert';

import 'package:dio/dio.dart';

/// Simple console logger for all API traffic.
///
/// Logs request method, URL, headers and body, plus response status, body and
/// duration. Some sensitive values (e.g., Authorization header) are masked.
class ApiLoggerInterceptor extends Interceptor {
  /// Set [RequestOptions.extra] with this key to skip logging.
  static const String suppressLogKey = 'suppressApiLogger';
  static const _reset = '\x1B[0m';
  static const _cyan = '\x1B[36m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _red = '\x1B[31m';
  static const _magenta = '\x1B[35m';
  static int _requestCounter = 0;

  static bool _isSuppressed(RequestOptions options) {
    return options.extra[suppressLogKey] == true;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final requestId = (++_requestCounter).toString();
    options.extra['requestId'] = requestId;
    options.extra['startTime'] = DateTime.now();

    if (_isSuppressed(options)) {
      super.onRequest(options, handler);
      return;
    }

    final method = options.method.toUpperCase();
    final uri = options.uri.toString();

    // Request line
    // ignore: avoid_print
    print('$_cyan[API REQUEST][$requestId] $method $uri$_reset');

    // Headers with light redaction
    final headers = Map<String, dynamic>.from(options.headers);
    if (headers.containsKey('Authorization')) {
      headers['Authorization'] = '***';
    }
    // ignore: avoid_print
    print('$_magenta  Headers: ${_stringify(headers)}$_reset');

    if (options.queryParameters.isNotEmpty) {
      // ignore: avoid_print
      print('$_magenta  Query: ${_stringify(options.queryParameters)}$_reset');
    }

    if (options.data != null) {
      // ignore: avoid_print
      print('$_yellow  Body: ${_stringify(options.data)}$_reset');
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (_isSuppressed(response.requestOptions)) {
      super.onResponse(response, handler);
      return;
    }

    final start = response.requestOptions.extra['startTime'] as DateTime?;
    final elapsed =
        start != null ? DateTime.now().difference(start).inMilliseconds : null;
    final requestId = response.requestOptions.extra['requestId'];
    final tag = requestId != null ? '[$requestId]' : '';

    final uri = response.requestOptions.uri.toString();
    final status = response.statusCode ?? 0;

    final color = status >= 200 && status < 300 ? _green : _yellow;
    final timing = elapsed != null ? ' (${elapsed}ms)' : '';

    // ignore: avoid_print
    print('$color[API RESPONSE]$tag $status $uri$timing$_reset');

    // Skip logging HTML content to avoid cluttering console
    if (_isHtmlContent(response.data)) {
      // ignore: avoid_print
      print('$_green  Data: <HTML content>$_reset');
    } else {
      // ignore: avoid_print
      print('$_green  Data: ${_stringify(response.data)}$_reset');
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_isSuppressed(err.requestOptions)) {
      super.onError(err, handler);
      return;
    }

    final uri = err.requestOptions.uri.toString();
    final status = err.response?.statusCode;
    final code = status != null ? status.toString() : 'ERR';
    final requestId = err.requestOptions.extra['requestId'];
    final tag = requestId != null ? '[$requestId]' : '';

    // ignore: avoid_print
    print('$_red[API ERROR]$tag $code $uri$_reset');
    // ignore: avoid_print
    print('$_red  Message: ${err.message}$_reset');

    if (err.response?.data != null) {
      final data = err.response!.data;
      // Skip logging HTML content (like 404 pages) to avoid cluttering console
      if (_isHtmlContent(data)) {
        // ignore: avoid_print
        print('$_red  Data: <HTML content - 404 page or similar>$_reset');
      } else {
        // ignore: avoid_print
        print('$_red  Data: ${_stringify(data)}$_reset');
      }
    }

    super.onError(err, handler);
  }

  /// Checks if response data contains HTML content
  static bool _isHtmlContent(dynamic data) {
    if (data is! String) return false;
    final content = data.trim();
    if (content.length > 1000) return true; // Likely HTML if very long
    return content.startsWith('<!DOCTYPE') ||
           content.startsWith('<html') ||
           content.contains('<script') ||
           content.contains('</html>') ||
           content.contains('Page not found');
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
