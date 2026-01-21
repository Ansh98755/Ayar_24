import 'dart:convert';

import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ayar24AccountsRepositoryProvider = Provider<Ayar24AccountsRepository>((
  ref,
) {
  return Ayar24AccountsRepository(ref);
});

class Ayar24AccountsRepository {
  Ayar24AccountsRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<CompanyBankAccount>> getCompanyBankAccounts() async {
    // Prefer `Checkout/GetPaymentMethods` because it returns the same list under
    // `PaymentMethods[].CompanyBankAccounts` and currently works reliably with JWT.
    try {
      return await _getCompanyBankAccountsFromPaymentMethods();
    } catch (e) {
      debugPrint(
        '[Ayar24AccountsRepository] PaymentMethods fetch failed, trying CompanyBankAccounts. error=$e',
      );
    }

    try {
      debugPrint(
        '[Ayar24AccountsRepository] GET ${ApiEndpoints.companyBankAccounts}',
      );

      final response = await _dio.get(ApiEndpoints.companyBankAccounts);
      final normalized = _normalizeData(response.data);

      debugPrint(
        '[Ayar24AccountsRepository] Response normalizedType=${normalized.runtimeType} status=${response.statusCode}',
      );

      if (normalized is Map<String, dynamic>) {
        final parsed = CompanyBankListResponse.fromJson(normalized);
        if (parsed.success) {
          debugPrint(
            '[Ayar24AccountsRepository] Loaded ${parsed.data.length} accounts',
          );
          return parsed.data;
        }
        throw ApiException(
          parsed.message ?? 'Failed to load Ayar24 bank accounts',
          statusCode: response.statusCode,
        );
      }

      if (normalized is List) {
        final accounts = normalized
            .whereType<Map<String, dynamic>>()
            .map(CompanyBankAccount.fromJson)
            .toList(growable: false);
        debugPrint(
          '[Ayar24AccountsRepository] Loaded ${accounts.length} accounts (list response)',
        );
        return accounts;
      }

      if (normalized == null) return const <CompanyBankAccount>[];

      throw const ApiException('Unexpected response for CompanyBankAccounts');
    } on DioException catch (e) {
      debugPrint(
        '[Ayar24AccountsRepository] CompanyBankAccounts DioException status=${e.response?.statusCode} message=${e.message}',
      );
      debugPrint(
        '[Ayar24AccountsRepository] CompanyBankAccounts DioException data=${e.response?.data}',
      );
      throw _wrapDioError(e, 'Failed to load Ayar24 bank accounts');
    }
  }

  Future<List<CompanyBankAccount>>
  _getCompanyBankAccountsFromPaymentMethods() async {
    try {
      debugPrint(
        '[Ayar24AccountsRepository] GET ${ApiEndpoints.checkoutGetPaymentMethods}',
      );
      final response = await _dio.get(ApiEndpoints.checkoutGetPaymentMethods);
      final normalized = _normalizeData(response.data);

      if (normalized is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response for GetPaymentMethods');
      }

      final methods =
          normalized['PaymentMethods'] ??
          normalized['paymentMethods'] ??
          normalized['Paymentmethods'];
      if (methods is! List) return const <CompanyBankAccount>[];

      for (final method in methods) {
        if (method is! Map<String, dynamic>) continue;
        final systemName =
            method['PaymentMethodSystemName'] ??
            method['paymentMethodSystemName'];
        final accounts =
            method['CompanyBankAccounts'] ??
            method['companyBankAccounts'] ??
            method['CompanybankAccounts'];
        if (accounts is! List || accounts.isEmpty) continue;

        final parsed = accounts
            .whereType<Map<String, dynamic>>()
            .map(CompanyBankAccount.fromJson)
            .toList(growable: false);
        debugPrint(
          '[Ayar24AccountsRepository] Loaded ${parsed.length} accounts from PaymentMethods systemName=$systemName',
        );
        return parsed;
      }

      debugPrint(
        '[Ayar24AccountsRepository] Loaded 0 accounts from PaymentMethods',
      );
      return const <CompanyBankAccount>[];
    } on DioException catch (e) {
      debugPrint(
        '[Ayar24AccountsRepository] PaymentMethods DioException status=${e.response?.statusCode} message=${e.message}',
      );
      debugPrint(
        '[Ayar24AccountsRepository] PaymentMethods DioException data=${e.response?.data}',
      );
      throw _wrapDioError(e, 'Failed to load payment methods');
    }
  }

  dynamic _normalizeData(dynamic data) {
    if (data is String) {
      try {
        return jsonDecode(data);
      } catch (_) {
        return data;
      }
    }
    return data;
  }

  ApiException _wrapDioError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data) ?? e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['Message'] ?? data['error'];
      if (msg is String && msg.trim().isNotEmpty) return msg;
    }

    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) {
          final msg =
              decoded['message'] ?? decoded['Message'] ?? decoded['error'];
          if (msg is String && msg.trim().isNotEmpty) return msg;
        }
      } catch (_) {
        // Ignore.
      }
      final text = data.trim();
      if (text.isNotEmpty) return text;
    }

    return null;
  }
}
