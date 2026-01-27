import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/static_pages_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StaticPagesRepository {
  StaticPagesRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<StaticPagesResponse> getStaticPages() async {
    try {
      final response = await _dio.get(ApiEndpoints.getStaticPages);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return StaticPagesResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetStaticPages');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load static pages');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final staticPagesRepositoryProvider = Provider<StaticPagesRepository>((ref) {
  return StaticPagesRepository(ref);
});
