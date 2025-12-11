import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddressRepository {
  AddressRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<CustomerAddress>> getAddresses() async {
    try {
      final response = await _dio.get(ApiEndpoints.getAddresses);
      final data = response.data;
      debugPrint('[AddressRepository] GetAddresses response: $data');
      final list = _extractList(data);
      if (list == null) {
        // No list found – treat empty maps as empty list to avoid crashing first-time users.
        if (data is Map && data.isEmpty) return const <CustomerAddress>[];
        throw const ApiException('Unexpected response for GetAddresses');
      }
      return list
          .whereType<Map<String, dynamic>>()
          .map(CustomerAddress.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _wrapDioError(e, 'Failed to load addresses');
    }
  }

  Future<CustomerAddress> add(AddressRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.addAddress,
        data: request.toJson(),
      );
      final data = response.data;
      debugPrint('[AddressRepository] AddAddress response: $data');
      final parsed = _extractAddress(data);
      if (parsed != null) return parsed;
      throw const ApiException('Unexpected response for AddAddress');
    } on DioException catch (e) {
      debugPrint('[AddressRepository] AddAddress error: $e');
      throw _wrapDioError(e, 'Failed to add address');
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
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in [
        'items',
        'Items',
        'addresses',
        'Addresses',
        'data',
        'Data',
        'addressesDto',
        'AddressesDto',
      ]) {
        final value = data[key];
        if (value is List) return value;
        if (value == null) return <dynamic>[];
      }
      if (data.isEmpty) return <dynamic>[];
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
