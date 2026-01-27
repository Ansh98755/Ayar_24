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
    debugPrint(
      '[AYAR24_ACCOUNTS] Repository.getCompanyBankAccounts() called',
    );
    
    try {
      debugPrint(
        '[AYAR24_ACCOUNTS] GET ${ApiEndpoints.companyBankAccounts}',
      );
      
      // Match exact pattern from working BankAccounts endpoint - let interceptor handle auth
      final response = await _dio.get(ApiEndpoints.companyBankAccounts);
      debugPrint(
        '[AYAR24_ACCOUNTS] Response received - statusCode: ${response.statusCode}',
      );
      debugPrint(
        '[AYAR24_ACCOUNTS] Response headers: ${response.headers.map}',
      );
      final normalized = _normalizeData(response.data);
      debugPrint(
        '[AYAR24_ACCOUNTS] Response data type: ${normalized.runtimeType}',
      );

      if (normalized is Map<String, dynamic>) {
        debugPrint(
          '[AYAR24_ACCOUNTS] Response is Map, parsing CompanyBankListResponse',
        );
        debugPrint(
          '[AYAR24_ACCOUNTS] Response keys: ${normalized.keys.toList()}',
        );
        final parsed = CompanyBankListResponse.fromJson(normalized);
        if (parsed.success) {
          debugPrint(
            '[AYAR24_ACCOUNTS] ✅ Successfully loaded ${parsed.data.length} accounts',
          );
          for (int i = 0; i < parsed.data.length; i++) {
            final account = parsed.data[i];
            debugPrint(
              '[AYAR24_ACCOUNTS] Account $i: ${account.bankName} - ${account.accountNumber}',
            );
          }
          return parsed.data;
        }
        debugPrint(
          '[AYAR24_ACCOUNTS] ❌ Response success=false, message: ${parsed.message}',
        );
        throw ApiException(
          parsed.message ?? 'Failed to load Ayar24 bank accounts',
          statusCode: response.statusCode,
        );
      }

      if (normalized is List) {
        debugPrint(
          '[AYAR24_ACCOUNTS] Response is List, parsing directly',
        );
        debugPrint(
          '[AYAR24_ACCOUNTS] List length: ${normalized.length}',
        );
        final accounts = normalized
            .whereType<Map<String, dynamic>>()
            .map(CompanyBankAccount.fromJson)
            .toList(growable: false);
        debugPrint(
          '[AYAR24_ACCOUNTS] ✅ Successfully loaded ${accounts.length} accounts (list response)',
        );
        for (int i = 0; i < accounts.length; i++) {
          final account = accounts[i];
          debugPrint(
            '[AYAR24_ACCOUNTS] Account $i: ${account.bankName} - ${account.accountNumber}',
          );
        }
        return accounts;
      }

      if (normalized == null) {
        debugPrint(
          '[AYAR24_ACCOUNTS] ⚠️ Response is null, returning empty list',
        );
        return const <CompanyBankAccount>[];
      }

      debugPrint(
        '[AYAR24_ACCOUNTS] ❌ Unexpected response type: ${normalized.runtimeType}',
      );
      throw const ApiException('Unexpected response for CompanyBankAccounts');
    } on DioException catch (e, stackTrace) {
      debugPrint(
        '[AYAR24_ACCOUNTS] ❌ DioException - status: ${e.response?.statusCode}, message: ${e.message}',
      );
      debugPrint(
        '[AYAR24_ACCOUNTS] DioException response data: ${e.response?.data}',
      );
      debugPrint(
        '[AYAR24_ACCOUNTS] DioException request path: ${e.requestOptions.path}',
      );
      debugPrint(
        '[AYAR24_ACCOUNTS] DioException request headers: ${e.requestOptions.headers}',
      );
      debugPrint(
        '[AYAR24_ACCOUNTS] DioException stack: $stackTrace',
      );
      throw _wrapDioError(e, 'Failed to load Ayar24 bank accounts');
    } catch (e, stackTrace) {
      debugPrint(
        '[AYAR24_ACCOUNTS] ❌ Unexpected error: $e',
      );
      debugPrint(
        '[AYAR24_ACCOUNTS] Error stack: $stackTrace',
      );
      rethrow;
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
