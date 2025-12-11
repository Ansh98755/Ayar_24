import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/features/profile/data/price_calculator_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PriceCalculatorRepository {
  PriceCalculatorRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<CalculatedMetalPrice>> calculate({required double weight}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.calculateMetalPrice,
        queryParameters: {'weight': weight},
      );

      final list = _extractList(response.data);
      if (list == null) {
        throw const ApiException('Unexpected response for CalculateMetalPrice');
      }

      final results = list
          .whereType<Map<String, dynamic>>()
          .map(_parsePrice)
          .toList(growable: false);

      results.sort((a, b) => a.label.compareTo(b.label));
      return results;
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to calculate metal prices');
    }
  }

  List<dynamic>? _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final success = data['success'];
      final message = data['message'];
      if (success == false) {
        throw ApiException(
          message?.toString() ?? 'Weight must be greater than 0',
        );
      }
      for (final key in ['items', 'data', 'value', 'prices']) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    return null;
  }

  CalculatedMetalPrice _parsePrice(Map<String, dynamic> json) {
    final metalRaw = (json['Metal'] ?? json['metal'] ?? '').toString();
    final metalTypeId = json['MetalTypeId'] ?? json['metalTypeId'];
    final purchaseRaw =
        (json['PurchasePrice'] ?? json['purchasePrice'] ?? '').toString();
    final sellRaw = (json['SellPrice'] ?? json['sellPrice'] ?? '').toString();

    return CalculatedMetalPrice(
      label: _labelFromMetal(metalRaw),
      metal: _asMetalType(metalTypeId),
      buyPrice: _parseNumber(purchaseRaw),
      sellPrice: _parseNumber(sellRaw),
    );
  }

  MetalType _asMetalType(dynamic value) {
    final id = value is num ? value.toInt() : int.tryParse('$value') ?? 1;
    return id == 2 ? MetalType.silver : MetalType.gold;
  }

  String _labelFromMetal(String value) {
    final normalized = value.trim();
    final karatMatch = RegExp(
      r'(?:Karat|Carat)\s*(\d{1,2})',
    ).firstMatch(normalized);
    if (karatMatch != null) {
      return '${karatMatch.group(1)}K';
    }
    if (normalized.toLowerCase().contains('silver')) return 'Silver';
    if (normalized.toLowerCase().contains('gold')) return 'Gold';
    if (normalized.isEmpty) return 'Metal';
    return normalized;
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
        .replaceAll(RegExp(r'[^\d\.-]+'), '')
        .replaceAll(RegExp(r'\s+'), '');

    final buffer = StringBuffer();
    for (final rune in normalized.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(arabicDigits[char] ?? char);
    }

    final match = RegExp(
      r'-?[0-9]+(?:\.[0-9]+)?',
    ).firstMatch(buffer.toString());
    final numeric = match?.group(0);
    return double.tryParse(numeric ?? '') ?? 0.0;
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final priceCalculatorRepositoryProvider = Provider<PriceCalculatorRepository>((
  ref,
) {
  return PriceCalculatorRepository(ref);
});
