import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/vault/model/vault_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VaultRepository {
  VaultRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Get vault information (all wallets with balances and recent transactions)
  Future<VaultDto> getVault() async {
    debugPrint('[GET VAULT] Fetching vault data...');
    debugPrint('[GET VAULT] Endpoint: ${ApiEndpoints.vaultGet}');
    try {
      final response = await _dio.get(ApiEndpoints.vaultGet);
      final data = response.data;
      debugPrint('[GET VAULT] Response status: ${response.statusCode}');
      debugPrint('[GET VAULT] Response data type: ${data.runtimeType}');

      if (data is Map<String, dynamic>) {
        // Log wallet structures before parsing
        final cashWalletData = data['CashWallet'] ?? data['cashWallet'];
        final goldWalletData = data['GoldWallet'] ?? data['goldWallet'];
        final silverWalletData = data['SilverWallet'] ?? data['silverWallet'];

        if (cashWalletData is Map) {
          final cashTransactions =
              cashWalletData['Transactions'] ?? cashWalletData['transactions'];
          debugPrint(
            '[GET VAULT] Cash wallet transactions type: ${cashTransactions.runtimeType}',
          );
          debugPrint(
            '[GET VAULT] Cash wallet transactions count: ${cashTransactions is List ? cashTransactions.length : 'N/A'}',
          );
        }
        if (goldWalletData is Map) {
          final goldTransactions =
              goldWalletData['Transactions'] ?? goldWalletData['transactions'];
          debugPrint(
            '[GET VAULT] Gold wallet transactions type: ${goldTransactions.runtimeType}',
          );
          debugPrint(
            '[GET VAULT] Gold wallet transactions count: ${goldTransactions is List ? goldTransactions.length : 'N/A'}',
          );
        }
        if (silverWalletData is Map) {
          final silverTransactions =
              silverWalletData['Transactions'] ??
              silverWalletData['transactions'];
          debugPrint(
            '[GET VAULT] Silver wallet transactions type: ${silverTransactions.runtimeType}',
          );
          debugPrint(
            '[GET VAULT] Silver wallet transactions count: ${silverTransactions is List ? silverTransactions.length : 'N/A'}',
          );
        }

        try {
          final vault = VaultDto.fromJson(data);
          debugPrint('[GET VAULT] Vault parsed successfully');
          return vault;
        } catch (e, stackTrace) {
          debugPrint('[GET VAULT] Error parsing VaultDto: $e');
          debugPrint('[GET VAULT] Stack trace: $stackTrace');
          rethrow;
        }
      }
      debugPrint(
        '[GET VAULT] ERROR: Unexpected response type: ${data.runtimeType}',
      );
      throw const ApiException('Unexpected response for GetVault');
    } on DioException catch (e) {
      debugPrint('[GET VAULT] DioException: ${e.message}');
      debugPrint('[GET VAULT] Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to load vault');
    } catch (e, stackTrace) {
      debugPrint('[GET VAULT] Unexpected error: $e');
      debugPrint('[GET VAULT] Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get live metal price (buy and sell prices)
  ///
  /// API Endpoint: GET /api/app/Vault/GetLiveMetalPrice
  /// Swagger: https://qaayar24gold.consulttechies.com/swagger/index.html#/Vault/GetLiveMetalPrice
  ///
  /// Response structure:
  /// {
  ///   "Success": bool,
  ///   "Message": string,
  ///   "Gold": {
  ///     "BuyPrice": string (formatted),
  ///     "SellPrice": string (formatted),
  ///     "BuyPriceValue": number (per gram),
  ///     "SellPriceValue": number (per gram),
  ///     "Increased": bool
  ///   },
  ///   "Silver": {
  ///     "BuyPrice": string (formatted),
  ///     "SellPrice": string (formatted),
  ///     "BuyPriceValue": number (per gram),
  ///     "SellPriceValue": number (per gram),
  ///     "Increased": bool
  ///   }
  /// }
  Future<LiveMetalPricesResponse> getLiveMetalPrice() async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [METAL PRICES] Fetching live metal prices...');
    debugPrint('║ Endpoint: ${ApiEndpoints.vaultGetLiveMetalPrice}');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    try {
      final response = await _dio.get(ApiEndpoints.vaultGetLiveMetalPrice);
      final data = response.data;

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint(
        '║ [METAL PRICES API] ===========================================',
      );
      debugPrint('║ RESPONSE RECEIVED');
      debugPrint('║ Status Code: ${response.statusCode}');
      debugPrint('║ Response Type: ${data.runtimeType}');
      debugPrint(
        '╠══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ FULL RAW RESPONSE:');
      debugPrint(
        '╠══════════════════════════════════════════════════════════════',
      );
      debugPrint('$data');
      debugPrint(
        '╠══════════════════════════════════════════════════════════════',
      );

      if (data is Map<String, dynamic>) {
        // Log the structure
        debugPrint('[METAL PRICES API] Top-level keys: ${data.keys.toList()}');
        debugPrint(
          '[METAL PRICES API] Success field: ${data['Success'] ?? data['success'] ?? 'NOT FOUND'}',
        );
        debugPrint(
          '[METAL PRICES API] Message field: ${data['Message'] ?? data['message'] ?? 'NOT FOUND'}',
        );

        // Log Gold data in detail
        final goldData = data['Gold'] ?? data['gold'];
        debugPrint(
          '╔══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ [METAL PRICES API] GOLD DATA ANALYSIS:');
        debugPrint(
          '╠══════════════════════════════════════════════════════════════',
        );
        if (goldData == null) {
          debugPrint('[METAL PRICES API] ⚠️⚠️⚠️ Gold data is NULL! ⚠️⚠️⚠️');
        } else {
          debugPrint(
            '[METAL PRICES API] Gold data type: ${goldData.runtimeType}',
          );
          debugPrint('[METAL PRICES API] Gold data value: $goldData');
          if (goldData is Map<String, dynamic>) {
            debugPrint(
              '[METAL PRICES API] Gold keys: ${goldData.keys.toList()}',
            );
            // Check ALL possible field names
            debugPrint(
              '[METAL PRICES API] Gold - BuyPrice: ${goldData['BuyPrice'] ?? goldData['buyPrice'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - SellPrice: ${goldData['SellPrice'] ?? goldData['sellPrice'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - BuyPriceValue: ${goldData['BuyPriceValue'] ?? goldData['buyPriceValue'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - SellPriceValue: ${goldData['SellPriceValue'] ?? goldData['sellPriceValue'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - BuyPricePerGram: ${goldData['BuyPricePerGram'] ?? goldData['buyPricePerGram'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - SellPricePerGram: ${goldData['SellPricePerGram'] ?? goldData['sellPricePerGram'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - Buy: ${goldData['Buy'] ?? goldData['buy'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - Sell: ${goldData['Sell'] ?? goldData['sell'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Gold - Increased: ${goldData['Increased'] ?? goldData['increased'] ?? 'NOT FOUND'}',
            );
            // Print all fields
            goldData.forEach((key, value) {
              debugPrint(
                '[METAL PRICES API] Gold[$key] = $value (${value.runtimeType})',
              );
            });
          }
        }
        debugPrint(
          '╚══════════════════════════════════════════════════════════════',
        );

        // Log Silver data in detail
        final silverData = data['Silver'] ?? data['silver'];
        debugPrint(
          '╔══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ [METAL PRICES API] SILVER DATA ANALYSIS:');
        debugPrint(
          '╠══════════════════════════════════════════════════════════════',
        );
        if (silverData == null) {
          debugPrint('[METAL PRICES API] ⚠️⚠️⚠️ Silver data is NULL! ⚠️⚠️⚠️');
        } else {
          debugPrint(
            '[METAL PRICES API] Silver data type: ${silverData.runtimeType}',
          );
          debugPrint('[METAL PRICES API] Silver data value: $silverData');
          if (silverData is Map<String, dynamic>) {
            debugPrint(
              '[METAL PRICES API] Silver keys: ${silverData.keys.toList()}',
            );
            // Check ALL possible field names
            debugPrint(
              '[METAL PRICES API] Silver - BuyPrice: ${silverData['BuyPrice'] ?? silverData['buyPrice'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - SellPrice: ${silverData['SellPrice'] ?? silverData['sellPrice'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - BuyPriceValue: ${silverData['BuyPriceValue'] ?? silverData['buyPriceValue'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - SellPriceValue: ${silverData['SellPriceValue'] ?? silverData['sellPriceValue'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - BuyPricePerGram: ${silverData['BuyPricePerGram'] ?? silverData['buyPricePerGram'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - SellPricePerGram: ${silverData['SellPricePerGram'] ?? silverData['sellPricePerGram'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - Buy: ${silverData['Buy'] ?? silverData['buy'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - Sell: ${silverData['Sell'] ?? silverData['sell'] ?? 'NOT FOUND'}',
            );
            debugPrint(
              '[METAL PRICES API] Silver - Increased: ${silverData['Increased'] ?? silverData['increased'] ?? 'NOT FOUND'}',
            );
            // Print all fields
            silverData.forEach((key, value) {
              debugPrint(
                '[METAL PRICES API] Silver[$key] = $value (${value.runtimeType})',
              );
            });
          }
        }
        debugPrint(
          '╚══════════════════════════════════════════════════════════════',
        );

        debugPrint(
          '╔══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ [METAL PRICES API] ATTEMPTING TO PARSE...');
        debugPrint(
          '╚══════════════════════════════════════════════════════════════',
        );

        final parsed = LiveMetalPricesResponse.fromJson(data);

        debugPrint(
          '╔══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ [METAL PRICES API] PARSED RESULT:');
        debugPrint(
          '╠══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ Success: ${parsed.success}');
        debugPrint('║ Message: ${parsed.message ?? 'N/A'}');
        debugPrint(
          '╠══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ GOLD:');
        debugPrint('║   BuyPrice (string): ${parsed.gold.buyPrice ?? 'NULL'}');
        debugPrint(
          '║   SellPrice (string): ${parsed.gold.sellPrice ?? 'NULL'}',
        );
        debugPrint('║   BuyPriceValue (double): ${parsed.gold.buyPriceValue}');
        debugPrint(
          '║   SellPriceValue (double): ${parsed.gold.sellPriceValue}',
        );
        debugPrint('║   Increased: ${parsed.gold.increased}');
        debugPrint(
          '╠══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ SILVER:');
        debugPrint(
          '║   BuyPrice (string): ${parsed.silver.buyPrice ?? 'NULL'}',
        );
        debugPrint(
          '║   SellPrice (string): ${parsed.silver.sellPrice ?? 'NULL'}',
        );
        debugPrint(
          '║   BuyPriceValue (double): ${parsed.silver.buyPriceValue}',
        );
        debugPrint(
          '║   SellPriceValue (double): ${parsed.silver.sellPriceValue}',
        );
        debugPrint('║   Increased: ${parsed.silver.increased}');
        debugPrint(
          '╚══════════════════════════════════════════════════════════════',
        );

        return parsed;
      }
      debugPrint(
        '[METAL PRICES API] ⚠️ ERROR: Unexpected response type: ${data.runtimeType}',
      );
      debugPrint('[METAL PRICES API] Response value: $data');
      throw const ApiException('Unexpected response for GetLiveMetalPrice');
    } on DioException catch (e) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [METAL PRICES API] ⚠️ DIO EXCEPTION!');
      debugPrint('║ Error: ${e.message}');
      debugPrint('║ Type: ${e.type}');
      debugPrint('║ Status Code: ${e.response?.statusCode}');
      debugPrint('║ Response Data: ${e.response?.data}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      throw _wrapDioError(e, fallback: 'Failed to load live metal prices');
    } catch (e, stackTrace) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [METAL PRICES API] ⚠️ UNEXPECTED ERROR!');
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      rethrow;
    }
  }

  /// Buy gold
  Future<VaultApiResponse> buyGold(BuyMetalRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vaultBuyGold,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return VaultApiResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for BuyGold');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to buy gold');
    }
  }

  /// Sell gold
  Future<VaultApiResponse> sellGold(SellMetalRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vaultSellGold,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return VaultApiResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for SellGold');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to sell gold');
    }
  }

  /// Buy silver
  Future<VaultApiResponse> buySilver(BuyMetalRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vaultBuySilver,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return VaultApiResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for BuySilver');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to buy silver');
    }
  }

  /// Sell silver
  Future<VaultApiResponse> sellSilver(SellMetalRequest request) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vaultSellSilver,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return VaultApiResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for SellSilver');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to sell silver');
    }
  }

  /// Add fund to cash wallet
  Future<VaultApiResponse> addFund(AddFundRequest request) async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [VAULT REPOSITORY] addFund API call');
    debugPrint('║ Endpoint: ${ApiEndpoints.vaultAddFund}');
    debugPrint('║ Request: ${request.toJson()}');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    try {
      final response = await _dio.post(
        ApiEndpoints.vaultAddFund,
        data: request.toJson(),
      );

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT REPOSITORY] addFund response received');
      debugPrint('║ Status Code: ${response.statusCode}');
      debugPrint('║ Response Data: ${response.data}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = VaultApiResponse.fromJson(data);
        debugPrint(
          '[VAULT REPOSITORY] Parsed response - Success: ${parsed.success}, PaymentUrl: ${parsed.paymentUrl}, TrackId: ${parsed.trackId}, Message: ${parsed.message}',
        );
        return parsed;
      }

      debugPrint(
        '[VAULT REPOSITORY] ERROR: Unexpected response type: ${data.runtimeType}',
      );
      throw const ApiException('Unexpected response for AddFund');
    } on DioException catch (e) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT REPOSITORY] ❌ DioException in addFund!');
      debugPrint('║ Error Type: ${e.type}');
      debugPrint('║ Error Message: ${e.message}');
      debugPrint('║ Status Code: ${e.response?.statusCode}');
      debugPrint('║ Response Data: ${e.response?.data}');
      debugPrint('║ Request URL: ${e.requestOptions.uri}');
      debugPrint('║ Request Data: ${e.requestOptions.data}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      throw _wrapDioError(e, fallback: 'Failed to add fund');
    } catch (e, stackTrace) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT REPOSITORY] ❌ Unexpected error in addFund!');
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      rethrow;
    }
  }

  /// Withdraw fund from cash wallet
  Future<VaultApiResponse> withdrawFund(WithdrawFundRequest request) async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [WITHDRAW FUND] Starting withdraw request...');
    debugPrint('║ Endpoint: ${ApiEndpoints.vaultWithdrawFund}');
    debugPrint('║ Request body: ${request.toJson()}');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    try {
      final response = await _dio.post(
        ApiEndpoints.vaultWithdrawFund,
        data: request.toJson(),
      );

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [WITHDRAW FUND] Response received');
      debugPrint('║ Status Code: ${response.statusCode}');
      debugPrint('║ Response Data: ${response.data}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = VaultApiResponse.fromJson(data);
        debugPrint(
          '[WITHDRAW FUND] Parsed response - Success: ${parsed.success}, Message: ${parsed.message}',
        );
        return parsed;
      }
      debugPrint(
        '[WITHDRAW FUND] ERROR: Unexpected response type: ${data.runtimeType}',
      );
      throw const ApiException('Unexpected response for WithdrawFund');
    } on DioException catch (e) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [WITHDRAW FUND] DioException occurred!');
      debugPrint('║ Error Type: ${e.type}');
      debugPrint('║ Error Message: ${e.message}');
      debugPrint('║ Status Code: ${e.response?.statusCode}');
      debugPrint('║ Response Data: ${e.response?.data}');
      debugPrint('║ Request URL: ${e.requestOptions.uri}');
      debugPrint('║ Request Data: ${e.requestOptions.data}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      throw _wrapDioError(e, fallback: 'Failed to withdraw fund');
    } catch (e, stackTrace) {
      debugPrint('[WITHDRAW FUND] Unexpected error: $e');
      debugPrint('[WITHDRAW FUND] Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Check payment status
  Future<VaultApiResponse> checkPaymentStatus(
    CheckPaymentStatusRequest request,
  ) async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [VAULT REPOSITORY] checkPaymentStatus API call');
    debugPrint('║ Endpoint: ${ApiEndpoints.vaultCheckPaymentStatus}');
    debugPrint('║ Request: ${request.toJson()}');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    try {
      final response = await _dio.post(
        ApiEndpoints.vaultCheckPaymentStatus,
        data: request.toJson(),
      );

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT REPOSITORY] checkPaymentStatus response received');
      debugPrint('║ Status Code: ${response.statusCode}');
      debugPrint('║ Response Data: ${response.data}');
      debugPrint('║ Response Headers: ${response.headers}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = VaultApiResponse.fromJson(data);
        debugPrint(
          '[VAULT REPOSITORY] Parsed response - Success: ${parsed.success}, PaymentStatus: ${parsed.paymentStatus}, Message: ${parsed.message}',
        );
        return parsed;
      }

      debugPrint(
        '[VAULT REPOSITORY] ERROR: Unexpected response type: ${data.runtimeType}',
      );
      throw const ApiException('Unexpected response for CheckPaymentStatus');
    } on DioException catch (e) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT REPOSITORY] ❌ DioException in checkPaymentStatus!');
      debugPrint('║ Error Type: ${e.type}');
      debugPrint('║ Error Message: ${e.message}');
      debugPrint('║ Status Code: ${e.response?.statusCode}');
      debugPrint('║ Response Data: ${e.response?.data}');
      debugPrint('║ Request URL: ${e.requestOptions.uri}');
      debugPrint('║ Request Data: ${e.requestOptions.data}');
      debugPrint('║ Request Headers: ${e.requestOptions.headers}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      throw _wrapDioError(e, fallback: 'Failed to check payment status');
    } catch (e, stackTrace) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint(
        '║ [VAULT REPOSITORY] ❌ Unexpected error in checkPaymentStatus!',
      );
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      rethrow;
    }
  }

  /// Get customer bank accounts
  Future<List<Map<String, dynamic>>> getCustomerBankAccounts() async {
    debugPrint('[BANK ACCOUNTS] Loading customer bank accounts...');
    debugPrint(
      '[BANK ACCOUNTS] Endpoint: ${ApiEndpoints.vaultGetCustomerBankAccounts}',
    );
    try {
      final response = await _dio.get(
        ApiEndpoints.vaultGetCustomerBankAccounts,
      );
      debugPrint('[BANK ACCOUNTS] Response status: ${response.statusCode}');
      debugPrint(
        '[BANK ACCOUNTS] Response data type: ${response.data.runtimeType}',
      );
      debugPrint('[BANK ACCOUNTS] Response data: ${response.data}');

      final data = response.data;
      List<Map<String, dynamic>> result = [];

      if (data is List) {
        result = data.whereType<Map<String, dynamic>>().toList();
        debugPrint('[BANK ACCOUNTS] Parsed as List: ${result.length} accounts');
      } else if (data is Map<String, dynamic>) {
        final list =
            data['items'] ??
            data['Items'] ??
            data['bankAccounts'] ??
            data['BankAccounts'] ??
            data['data'];
        if (list is List) {
          result = list.whereType<Map<String, dynamic>>().toList();
          debugPrint(
            '[BANK ACCOUNTS] Parsed from Map: ${result.length} accounts',
          );
        }
      }

      for (int i = 0; i < result.length; i++) {
        debugPrint(
          '[BANK ACCOUNTS] Account $i keys: ${result[i].keys.toList()}',
        );
        debugPrint(
          '[BANK ACCOUNTS] Account $i Id: ${result[i]['Id'] ?? result[i]['id']}',
        );
      }

      return result;
    } on DioException catch (e) {
      debugPrint('[BANK ACCOUNTS] DioException: ${e.message}');
      debugPrint('[BANK ACCOUNTS] Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to load bank accounts');
    }
  }

  /// Get payment options
  Future<PaymentOptionsResponse> getPaymentOptions() async {
    try {
      final response = await _dio.get(ApiEndpoints.vaultGetPaymentOptions);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        try {
          return PaymentOptionsResponse.fromJson(data);
        } catch (e, stackTrace) {
          debugPrint('Error parsing PaymentOptionsResponse: $e');
          debugPrint('Response data: $data');
          debugPrint('Stack trace: $stackTrace');
          rethrow;
        }
      }
      debugPrint(
        'Unexpected response type for GetPaymentOptions: ${data.runtimeType}',
      );
      debugPrint('Response data: $data');
      throw const ApiException('Unexpected response for GetPaymentOptions');
    } on DioException catch (e) {
      debugPrint('DioException in getPaymentOptions: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to load payment options');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in getPaymentOptions: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get transactions
  Future<TransactionsResponse> getTransactions(
    GetTransactionsRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.vaultGetTransactions,
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        try {
          return TransactionsResponse.fromJson(data);
        } catch (e, stackTrace) {
          debugPrint('Error parsing TransactionsResponse: $e');
          debugPrint('Response data: $data');
          debugPrint('Stack trace: $stackTrace');
          rethrow;
        }
      }
      debugPrint(
        'Unexpected response type for GetTransactions: ${data.runtimeType}',
      );
      debugPrint('Response data: $data');
      throw const ApiException('Unexpected response for GetTransactions');
    } on DioException catch (e) {
      debugPrint('DioException in getTransactions: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to load transactions');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in getTransactions: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Send vault OTP
  Future<VaultApiResponse> sendVaultOtp() async {
    debugPrint('[SEND OTP] Sending vault OTP request...');
    debugPrint('[SEND OTP] Endpoint: ${ApiEndpoints.vaultSendOtp}');
    try {
      final response = await _dio.post(
        ApiEndpoints.vaultSendOtp,
        data: const SendVaultOtpRequest().toJson(),
      );
      debugPrint('[SEND OTP] Response status: ${response.statusCode}');
      debugPrint('[SEND OTP] Response data: ${response.data}');

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = VaultApiResponse.fromJson(data);
        debugPrint(
          '[SEND OTP] Parsed response - Success: ${parsed.success}, Message: ${parsed.message}',
        );
        if (!parsed.success) {
          final message = parsed.message ?? 'Failed to send OTP';
          debugPrint('[SEND OTP] OTP request failed: $message');
          throw ApiException(message);
        }
        return parsed;
      }
      debugPrint('[SEND OTP] Unexpected response type: ${data.runtimeType}');
      throw const ApiException('Unexpected response for SendVaultOTP');
    } on DioException catch (e) {
      debugPrint('[SEND OTP] DioException: ${e.message}');
      debugPrint('[SEND OTP] Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to send OTP');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    String? message;
    if (e.response?.data is Map) {
      final data = e.response!.data as Map;
      // API returns "Message" (PascalCase) or "message" (camelCase)
      final msg = data['Message'] ?? data['message'];
      if (msg != null && msg is String && msg.isNotEmpty) {
        message = msg;
      }
    }
    return ApiException(message ?? e.message ?? fallback, statusCode: status);
  }
}

final vaultRepositoryProvider = Provider<VaultRepository>(
  (ref) => VaultRepository(ref),
);
