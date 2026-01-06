import 'package:ayar_app/core/network/api_logger.dart';
import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MetalPriceRepository {
  MetalPriceRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Options? _logOptions(bool suppressLogs) {
    if (!suppressLogs) return null;
    return Options(extra: {ApiLoggerInterceptor.suppressLogKey: true});
  }

  Future<MetalPricesPayload> getLatestMetalPrices({
    bool suppressLogs = false,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getLatestMetalPrices,
        options: _logOptions(suppressLogs),
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response for GetLatestMetalPrices');
      }
      final goldRaw =
          (data['Gold'] ??
                  data['gold'] ??
                  data['goldPrices'] ??
                  data['gold_prices']) as List<dynamic>? ??
              const [];
      final silverRaw =
          (data['Silver'] ??
                  data['silver'] ??
                  data['silverPrices'] ??
                  data['silver_prices']) as List<dynamic>? ??
              const [];
      final gold = goldRaw
          .whereType<Map<String, dynamic>>()
          .map(_parseEntry)
          .toList(growable: false);
      final silver = silverRaw
          .whereType<Map<String, dynamic>>()
          .map(_parseEntry)
          .toList(growable: false);
      return MetalPricesPayload(gold: gold, silver: silver);
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load metal prices');
    }
  }

  Future<List<MetalHistoryPoint>> getMetalPriceHistory({
    required MetalType metal,
    required ChartRange range,
    bool suppressLogs = false,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getMetalPriceHistory,
        queryParameters: {
          'metalTypeId': metal.apiId,
          'range': range.apiParam,
        },
        options: _logOptions(suppressLogs),
      );
      final data = response.data;
      if (data is! List) {
        throw const ApiException('Unexpected response for GetMetalPriceHistory');
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map(_parseHistoryPoint)
          .toList(growable: false);
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load metal history');
    }
  }

  MetalPriceEntry _parseEntry(Map<String, dynamic> json) {
    final label = (json['PurityType'] ?? json['purityType'] ?? '') as String;
    final rawValue = (json['Value'] ?? json['value'] ?? '') as String;
    final parsedValue = _parseNumber(rawValue);
    final hasIncreased = json['HasPriceIncreased'] as bool? ?? false;
    return MetalPriceEntry(
      purityType: label,
      valueLabel: rawValue,
      hasPriceIncreased: hasIncreased,
      numericValue: parsedValue,
    );
  }

  MetalHistoryPoint _parseHistoryPoint(Map<String, dynamic> json) {
    final rawTime = json['Time'] ?? json['time'];
    final millis = rawTime is num ? rawTime.toInt() : int.tryParse('$rawTime') ?? 0;
    final rawValue = (json['Value'] ?? json['value'] ?? '') as String;
    final parsedValue = _parseNumber(rawValue);
    return MetalHistoryPoint(
      time: DateTime.fromMillisecondsSinceEpoch(millis),
      value: parsedValue,
    );
  }

  double _parseNumber(String raw) {
    const arabicDigits = {
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
    };

    final normalized = raw
        .replaceAll('٫', '.')
        .replaceAll('٬', '')
        .replaceAll(',', '.')
        .replaceAll('\u200f', '')
        .replaceAll(RegExp(r'\s+'), '');

    final buffer = StringBuffer();
    for (final rune in normalized.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(arabicDigits[char] ?? char);
    }

    final match = RegExp(r'-?[0-9]+(\.[0-9]+)?').firstMatch(buffer.toString());
    final numeric = match?.group(0);
    return double.tryParse(numeric ?? '') ?? 0.0;
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final metalPriceRepositoryProvider = Provider<MetalPriceRepository>(
  (ref) => MetalPriceRepository(ref),
);
