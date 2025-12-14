import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/state/model/state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StateRepository {
  StateRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Fetches all states for a given country ID.
  /// Returns an empty list if the country has no states or if the request fails.
  Future<List<State>> getStatesByCountryId(int countryId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getStatesByCountryId(countryId),
      );
      final data = response.data;
      
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(State.fromJson)
            .toList();
      }
      
      if (data is Map<String, dynamic>) {
        final list = data['items'] ?? 
                     data['Items'] ?? 
                     data['states'] ?? 
                     data['States'] ??
                     data['data'];
        if (list is List) {
          return list
              .whereType<Map<String, dynamic>>()
              .map(State.fromJson)
              .toList();
        }
      }
      
      // Return empty list if no states found (some countries may not have states)
      return const <State>[];
    } on DioException catch (e) {
      // If 404 or empty response, return empty list (country may not have states)
      if (e.response?.statusCode == 404) {
        return const <State>[];
      }
      throw _wrapDioError(e, fallback: 'Failed to load states');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final stateRepositoryProvider = Provider<StateRepository>(
  (ref) => StateRepository(ref),
);

