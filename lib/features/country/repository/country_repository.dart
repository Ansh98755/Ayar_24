import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/country/model/country.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CountryRepository {
  CountryRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<Country>> getAllCountries() async {
    try {
      final response = await _dio.get(ApiEndpoints.getAllCountries);
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(Country.fromJson)
            .toList();
      }
      if (data is Map<String, dynamic>) {
        final list = data['items'] ?? data['Items'] ?? data['countries'];
        if (list is List) {
          return list
              .whereType<Map<String, dynamic>>()
              .map(Country.fromJson)
              .toList();
        }
      }
      throw const ApiException('Unexpected response for GetAllCountries');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load countries');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final countryRepositoryProvider = Provider<CountryRepository>(
  (ref) => CountryRepository(ref),
);
