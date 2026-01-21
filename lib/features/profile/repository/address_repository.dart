import 'dart:convert';
import 'dart:io';

import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// #region agent log
void _log(String location, String message, Map<String, dynamic> data, {String? hypothesisId}) {
  try {
    final logFile = File('/Users/naveenchoudhary/Documents/AyarApp/ayar_app/.cursor/debug.log');
    final entry = jsonEncode({
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'location': location,
      'message': message,
      'data': data,
      'sessionId': 'debug-session',
      'runId': 'run1',
      if (hypothesisId != null) 'hypothesisId': hypothesisId,
    });
    logFile.writeAsStringSync('$entry\n', mode: FileMode.append);
  } catch (_) {}
}
// #endregion

class AddressRepository {
  AddressRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<CustomerAddress>> getAddresses() async {
    try {
      final response = await _dio.get(ApiEndpoints.getAddresses);
      final data = response.data;
      debugPrint('[AddressRepository] GetAddresses response: $data');
      debugPrint('[AddressRepository] Response data type: ${data.runtimeType}');
      
      final list = _extractList(data);
      debugPrint('[AddressRepository] Extracted list: ${list?.length ?? 'null'} items');
      
      if (list == null) {
        // No list found – treat empty maps as empty list to avoid crashing first-time users.
        if (data is Map && data.isEmpty) return const <CustomerAddress>[];
        throw const ApiException('Unexpected response for GetAddresses');
      }
      
      final addresses = list
          .whereType<Map<String, dynamic>>()
          .map((json) {
            debugPrint('[AddressRepository] Parsing address JSON: $json');
            try {
              return CustomerAddress.fromJson(json);
            } catch (e) {
              debugPrint('[AddressRepository] Error parsing address: $e');
              rethrow;
            }
          })
          .toList();
      
      debugPrint('[AddressRepository] Parsed ${addresses.length} addresses successfully');
      return addresses;
    } on DioException catch (e) {
      debugPrint('[AddressRepository] DioException: ${e.message}');
      debugPrint('[AddressRepository] Response: ${e.response?.data}');
      throw _wrapDioError(e, 'Failed to load addresses');
    } catch (e, stackTrace) {
      debugPrint('[AddressRepository] Unexpected error: $e');
      debugPrint('[AddressRepository] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<CustomerAddress> add(AddressRequest request) async {
    // #region agent log
    _log('address_repository.dart:add', 'Add address API call starting', {
      'endpoint': ApiEndpoints.addAddress,
      'requestJson': request.toJson(),
    }, hypothesisId: 'D');
    // #endregion
    
    try {
      final requestJson = request.toJson();
      
      // #region agent log
      _log('address_repository.dart:add', 'Request JSON before API call', {
        'requestJson': requestJson,
        'hasCountryId': requestJson.containsKey('CountryId') && requestJson['CountryId'] != null,
        'hasStateProvinceId': requestJson.containsKey('StateProvinceId') && requestJson['StateProvinceId'] != null,
      }, hypothesisId: 'C,D');
      // #endregion
      
      final response = await _dio.post(
        ApiEndpoints.addAddress,
        data: requestJson,
      );
      
      // #region agent log
      _log('address_repository.dart:add', 'API response received', {
        'statusCode': response.statusCode,
        'responseData': response.data,
        'responseDataType': response.data.runtimeType.toString(),
      }, hypothesisId: 'D');
      // #endregion
      
      final data = response.data;
      debugPrint('[AddressRepository] AddAddress response: $data');
      
      final parsed = _extractAddress(data);
      
      // #region agent log
      _log('address_repository.dart:add', 'Address extraction result', {
        'parsed': parsed != null,
        'parsedAddressId': parsed?.id,
      }, hypothesisId: 'D');
      // #endregion
      
      if (parsed != null) {
        // #region agent log
        _log('address_repository.dart:add', 'Add address successful', {
          'addressId': parsed.id,
        }, hypothesisId: 'D');
        // #endregion
        return parsed;
      }
      
      // #region agent log
      _log('address_repository.dart:add', 'Failed to extract address from response', {
        'responseData': data,
      }, hypothesisId: 'D');
      // #endregion
      
      throw const ApiException('Unexpected response for AddAddress');
    } on DioException catch (e) {
      // #region agent log
      _log('address_repository.dart:add', 'DioException in add address', {
        'error': e.toString(),
        'message': e.message,
        'statusCode': e.response?.statusCode,
        'responseData': e.response?.data,
      }, hypothesisId: 'E');
      // #endregion
      
      debugPrint('[AddressRepository] AddAddress error: $e');
      throw _wrapDioError(e, 'Failed to add address');
    } catch (e) {
      // #region agent log
      _log('address_repository.dart:add', 'Unexpected error in add address', {
        'error': e.toString(),
        'errorType': e.runtimeType.toString(),
      }, hypothesisId: 'E');
      // #endregion
      rethrow;
    }
  }

  Future<CustomerAddress> update(AddressRequest request) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.updateAddress,
        data: request.toJson(),
      );
      final data = response.data;
      debugPrint('[AddressRepository] UpdateAddress response: $data');
      final parsed = _extractAddress(data);
      if (parsed != null) return parsed;
      throw const ApiException('Unexpected response for UpdateAddress');
    } on DioException catch (e) {
      debugPrint('[AddressRepository] UpdateAddress error: $e');
      throw _wrapDioError(e, 'Failed to update address');
    }
  }

  Future<void> delete(int id) async {
    try {
      await _dio.delete(ApiEndpoints.deleteAddress(id));
    } on DioException catch (e) {
      debugPrint('[AddressRepository] DeleteAddress error: $e');
      throw _wrapDioError(e, 'Failed to delete address');
    }
  }

  List<dynamic>? _extractList(dynamic data) {
    if (data is List) {
      debugPrint('[AddressRepository] Data is already a List with ${data.length} items');
      return data;
    }
    if (data is Map<String, dynamic>) {
      debugPrint('[AddressRepository] Data is Map, checking keys: ${data.keys.toList()}');
      // Check for common list keys
      for (final key in [
        'data',
        'Data',
        'items',
        'Items',
        'addresses',
        'Addresses',
        'addressesDto',
        'AddressesDto',
      ]) {
        if (data.containsKey(key)) {
          final value = data[key];
          debugPrint('[AddressRepository] Found key "$key": type=${value.runtimeType}, isList=${value is List}');
          if (value is List) {
            debugPrint('[AddressRepository] Found list under key: $key with ${value.length} items');
            return value;
          }
        }
      }
      // If no list found and map is empty, return empty list
      if (data.isEmpty) {
        debugPrint('[AddressRepository] Map is empty, returning empty list');
        return <dynamic>[];
      }
      debugPrint('[AddressRepository] No list found in map, returning null');
    }
    return null;
  }

  CustomerAddress? _extractAddress(dynamic data) {
    if (data is Map<String, dynamic>) {
      final candidates = ['data', 'Data', 'address', 'Address', 'addressDto'];
      for (final key in candidates) {
        final value = data[key];
        if (value is Map<String, dynamic>) {
          return CustomerAddress.fromJson(value);
        }
      }
      // Fallback: treat whole map as object
      return CustomerAddress.fromJson(data);
    }
    return null;
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(ref);
});
