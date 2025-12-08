import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Lightweight logger to surface product list/detail API traffic in debug
/// output for QA.
class CollectionApiLogger {
  static final _encoder = const JsonEncoder.withIndent('  ');

  static void logRequest({
    required String scope,
    required String method,
    required String url,
    Map<String, dynamic>? query,
    dynamic body,
  }) {
    debugPrint('[$scope][REQUEST] $method $url');
    if (query != null && query.isNotEmpty) {
      debugPrint('[$scope][QUERY] ${_encoder.convert(query)}');
    }
    if (body != null) {
      debugPrint('[$scope][BODY] ${_stringify(body)}');
    }
  }

  static void logResponse({
    required String scope,
    int? status,
    dynamic data,
    Duration? elapsed,
  }) {
    final timing =
        elapsed != null ? ' in ${elapsed.inMilliseconds}ms' : '';
    debugPrint('[$scope][RESPONSE] status=${status ?? 0}$timing');
    debugPrint('[$scope][DATA] ${_stringify(data)}');
  }

  static void logError({
    required String scope,
    required DioException error,
  }) {
    final status = error.response?.statusCode;
    debugPrint('[$scope][ERROR] status=${status ?? 'ERR'} message=${error.message}');
    if (error.response?.data != null) {
      debugPrint('[$scope][ERROR DATA] ${_stringify(error.response!.data)}');
    }
  }

  static String _stringify(dynamic value) {
    try {
      if (value == null) return 'null';
      if (value is String) return value;
      if (value is Map || value is List) {
        return _encoder.convert(value);
      }
      return value.toString();
    } catch (_) {
      return value.toString();
    }
  }
}
