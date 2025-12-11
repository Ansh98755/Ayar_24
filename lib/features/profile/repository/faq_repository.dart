import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/faq_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FaqRepository {
  FaqRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<FaqEntry>> getFaqs() async {
    try {
      final response = await _dio.get(ApiEndpoints.getFaqs);
      final list = _extractList(response.data);
      if (list == null) {
        throw const ApiException('Unexpected response for GetFaqs');
      }
      final faqs =
          list
              .whereType<Map<String, dynamic>>()
              .map(FaqEntry.fromJson)
              .toList();
      faqs.sort((a, b) {
        final orderA = a.displayOrder ?? 0;
        final orderB = b.displayOrder ?? 0;
        if (orderA == orderB) {
          return (a.id ?? 0).compareTo(b.id ?? 0);
        }
        return orderA.compareTo(orderB);
      });
      return faqs;
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load FAQs');
    }
  }

  List<dynamic>? _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in ['faqs', 'Faqs', 'FAQs', 'items', 'Items']) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    return null;
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final faqRepositoryProvider = Provider<FaqRepository>((ref) {
  return FaqRepository(ref);
});
