import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/state/model/state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StateRepository {
  StateRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Fetches all states for a given country ID.
  /// Returns an empty list if the country has no states or if the request fails.
  /// 
  /// The API returns a direct array of state objects with Id and Name properties.
  Future<List<State>> getStatesByCountryId(int countryId, {bool addSelectStateItem = false}) async {
    try {
      final endpoint = ApiEndpoints.getStatesByCountryId(countryId, addSelectStateItem: addSelectStateItem);
      debugPrint('[StateRepository] Fetching states for countryId: $countryId');
      debugPrint('[StateRepository] Endpoint: $endpoint');
      
      final response = await _dio.get(endpoint);
      final data = response.data;
      
      debugPrint('[StateRepository] Response status: ${response.statusCode}');
      debugPrint('[StateRepository] Response data type: ${data.runtimeType}');
      
      // Only log data if it's not HTML (to avoid cluttering console with HTML/JS)
      if (data is! String || !_isHtmlContent(data)) {
        debugPrint('[StateRepository] Response data: $data');
      } else {
        debugPrint('[StateRepository] Response is HTML (likely 404 page), skipping data log');
      }
      
      // The API returns a direct array: [{ "Id": 1034, "Name": "Al Ahmadi" }, ...]
      if (data is List) {
        final states = data
            .whereType<Map<String, dynamic>>()
            .map((json) {
              // Map the response to include countryId for the State model
              return State.fromJson({
                ...json,
                'CountryId': countryId,
              });
            })
            .toList();
        debugPrint('[StateRepository] Parsed ${states.length} states from direct array');
        return states;
      }
      
      // Fallback: Try to find list in a Map structure (for backward compatibility)
      if (data is Map<String, dynamic>) {
        // Try multiple possible keys for the states list
        final list = data['items'] ?? 
                     data['Items'] ?? 
                     data['states'] ?? 
                     data['States'] ??
                     data['data'] ??
                     data['Data'] ??
                     data['stateProvinces'] ??
                     data['StateProvinces'];
        debugPrint('[StateRepository] Looking for list in Map, found: ${list?.runtimeType}');
        if (list is List) {
          final states = list
              .whereType<Map<String, dynamic>>()
              .map((json) {
                return State.fromJson({
                  ...json,
                  'CountryId': countryId,
                });
              })
              .toList();
          debugPrint('[StateRepository] Parsed ${states.length} states from Map');
          return states;
        }
      }
      
      // Return empty list if no states found (some countries may not have states)
      debugPrint('[StateRepository] No states found, returning empty list');
      return const <State>[];
    } on DioException catch (e) {
      // Handle 404 errors gracefully (some countries may not have states)
      if (e.response?.statusCode == 404) {
        debugPrint('[StateRepository] 404 error - Country $countryId may not have states, returning empty list');
        return const <State>[];
      }
      
      // Log error without HTML content
      debugPrint('[StateRepository] DioException: ${e.message}');
      final responseData = e.response?.data;
      if (responseData is String && _isHtmlContent(responseData)) {
        debugPrint('[StateRepository] Error response is HTML (likely 404 page)');
      } else {
        debugPrint('[StateRepository] Error response: $responseData');
      }
      
      throw _wrapDioError(e, fallback: 'Failed to load states');
    } catch (e) {
      debugPrint('[StateRepository] Error: $e');
      rethrow;
    }
  }

  /// Checks if a string contains HTML content
  bool _isHtmlContent(String content) {
    if (content.length > 1000) return true; // Likely HTML if very long
    return content.trim().startsWith('<!DOCTYPE') ||
           content.trim().startsWith('<html') ||
           content.contains('<script') ||
           content.contains('</html>');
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

