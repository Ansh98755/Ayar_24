import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bankAccountRepositoryProvider = Provider<BankAccountRepository>((ref) {
  return BankAccountRepository(ref);
});

class BankAccountRepository {
  BankAccountRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<CompanyBankAccount>> getCompanyBanks() async {
    final response = await _dio.get('/api/app/Customer/CompanyBankAccounts');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final parsed = CompanyBankListResponse.fromJson(data);
      if (parsed.success) return parsed.data;
      throw Exception(parsed.message ?? 'Failed to load company banks');
    }
    throw const FormatException('Unexpected response for company banks');
  }

  Future<List<BankAccount>> getBankAccounts() async {
    final response = await _dio.get('/api/app/Customer/BankAccounts');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final parsed = BankAccountListResponse.fromJson(data);
      if (parsed.success) return parsed.data;
      throw Exception(parsed.message ?? 'Failed to load bank accounts');
    }
    throw const FormatException('Unexpected response for bank accounts');
  }

  Future<BankAccount> addAccount({
    required int bankId,
    required String accountHolderName,
    required String accountNumber,
    required String iban,
    required String swiftCode,
  }) async {
    final payload = {
      'BankId': bankId,
      'AccountHolderName': accountHolderName,
      'AccountNumber': accountNumber,
      'IBAN': iban,
      'SwiftCode': swiftCode,
    };
    final response = await _dio.post(
      '/api/app/Customer/BankAccountAdd',
      data: payload,
    );
    return _parseSingle(response.data, 'Failed to add bank account');
  }

  Future<BankAccount> updateAccount({
    required int id,
    required int bankId,
    required String accountHolderName,
    required String accountNumber,
    required String iban,
    required String swiftCode,
  }) async {
    final payload = {
      'Id': id,
      'BankId': bankId,
      'AccountHolderName': accountHolderName,
      'AccountNumber': accountNumber,
      'IBAN': iban,
      'SwiftCode': swiftCode,
    };
    final response = await _dio.put(
      '/api/app/Customer/BankAccountEdit',
      data: payload,
    );
    return _parseSingle(response.data, 'Failed to update bank account');
  }

  Future<void> deleteAccount(int id) async {
    final response =
        await _dio.delete('/api/app/Customer/BankAccountDelete/$id');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      if (success) return;
      final message =
          (data['message'] ?? data['Message']) as String? ??
          'Failed to delete bank account';
      throw Exception(message);
    }
    throw const FormatException('Unexpected response for delete account');
  }

  Future<void> setDefault(int id) async {
    final response =
        await _dio.post('/api/app/Customer/BankAccountDefault/$id');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      if (success) return;
      final message =
          (data['message'] ?? data['Message']) as String? ??
          'Failed to set default account';
      throw Exception(message);
    }
    throw const FormatException('Unexpected response for default account');
  }

  BankAccount _parseSingle(dynamic data, String fallback) {
    if (data is Map<String, dynamic>) {
      final parsed = BankAccountResponse.fromJson(data);
      if (parsed.success && parsed.data != null) return parsed.data!;
      throw Exception(parsed.message ?? fallback);
    }
    throw FormatException(fallback);
  }
}
