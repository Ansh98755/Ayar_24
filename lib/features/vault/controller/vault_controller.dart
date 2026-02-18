import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/features/vault/model/vault_models.dart';
import 'package:ayar_app/features/vault/repository/vault_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VaultState {
  const VaultState({
    this.vault,
    this.livePrices,
    this.loading = false,
    this.errorMessage,
    this.hasLoaded = false,
  });

  final VaultDto? vault;
  final LiveMetalPricesResponse? livePrices;
  final bool loading;
  final String? errorMessage;
  final bool hasLoaded;

  VaultState copyWith({
    VaultDto? vault,
    LiveMetalPricesResponse? livePrices,
    bool? loading,
    Object? errorMessage = _sentinel,
    bool? hasLoaded,
  }) {
    return VaultState(
      vault: vault ?? this.vault,
      livePrices: livePrices ?? this.livePrices,
      loading: loading ?? this.loading,
      errorMessage:
          identical(errorMessage, _sentinel)
              ? this.errorMessage
              : errorMessage as String?,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class VaultController extends StateNotifier<VaultState> {
  VaultController(this._ref) : super(const VaultState());

  final Ref _ref;

  VaultRepository get _repo => _ref.read(vaultRepositoryProvider);

  Future<void> load({bool force = false}) async {
    final session = _ref.read(appSessionControllerProvider).valueOrNull;
    if (session?.loggedIn != true) {
      debugPrint('[VAULT CONTROLLER] Skipping load - user not logged in');
      return;
    }
    if (state.loading || (state.hasLoaded && !force)) return;

    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [VAULT CONTROLLER] Loading vault data (force: $force)');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    state = state.copyWith(loading: true, errorMessage: null);

    try {
      debugPrint('[VAULT CONTROLLER] Fetching vault...');
      final vault = await _repo.getVault();
      debugPrint('[VAULT CONTROLLER] Vault loaded successfully');
      debugPrint(
        '[VAULT CONTROLLER] Gold wallet buy price: ${vault.goldWallet.buyPrice}',
      );
      debugPrint(
        '[VAULT CONTROLLER] Gold wallet sell price: ${vault.goldWallet.sellPrice}',
      );
      debugPrint(
        '[VAULT CONTROLLER] Silver wallet buy price: ${vault.silverWallet.buyPrice}',
      );
      debugPrint(
        '[VAULT CONTROLLER] Silver wallet sell price: ${vault.silverWallet.sellPrice}',
      );

      debugPrint('[VAULT CONTROLLER] Fetching live metal prices...');
      final livePrices = await _repo.getLiveMetalPrice();
      debugPrint('[VAULT CONTROLLER] Live prices loaded successfully');
      debugPrint(
        '[VAULT CONTROLLER] Live Gold Buy: ${livePrices.gold.buyPriceValue} (${livePrices.gold.buyPrice})',
      );
      debugPrint(
        '[VAULT CONTROLLER] Live Gold Sell: ${livePrices.gold.sellPriceValue} (${livePrices.gold.sellPrice})',
      );
      debugPrint(
        '[VAULT CONTROLLER] Live Silver Buy: ${livePrices.silver.buyPriceValue} (${livePrices.silver.buyPrice})',
      );
      debugPrint(
        '[VAULT CONTROLLER] Live Silver Sell: ${livePrices.silver.sellPriceValue} (${livePrices.silver.sellPrice})',
      );

      state = state.copyWith(
        vault: vault,
        livePrices: livePrices,
        loading: false,
        hasLoaded: true,
        errorMessage: null,
      );
      debugPrint('[VAULT CONTROLLER] State updated with new data');
    } catch (e, stackTrace) {
      debugPrint('[VAULT CONTROLLER] Error loading vault data: $e');
      debugPrint('[VAULT CONTROLLER] Stack trace: $stackTrace');
      state = state.copyWith(
        loading: false,
        errorMessage: e is ApiException ? e.message : e.toString(),
        hasLoaded: true,
      );
    }
  }

  Future<TransactionsResponse?> loadTransactions({
    required int walletTypeId,
    int pageIndex = 0,
    int pageSize = 10,
  }) async {
    try {
      return await _repo.getTransactions(
        GetTransactionsRequest(
          walletTypeId: walletTypeId,
          pageIndex: pageIndex,
          pageSize: pageSize,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Error loading transactions: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint(
        'Request params: walletTypeId=$walletTypeId, pageIndex=$pageIndex, pageSize=$pageSize',
      );
      return null;
    }
  }

  Future<VaultApiResponse?> buyGold({
    required double weight,
    String? paymentMethod,
    String? otp,
  }) async {
    try {
      return await _repo.buyGold(
        BuyMetalRequest(weight: weight, paymentMethod: paymentMethod, otp: otp),
      );
    } catch (e) {
      debugPrint('Error buying gold: $e');
      return null;
    }
  }

  Future<VaultApiResponse?> sellGold({
    required double weight,
    String? otp,
  }) async {
    try {
      return await _repo.sellGold(SellMetalRequest(weight: weight, otp: otp));
    } catch (e) {
      debugPrint('Error selling gold: $e');
      return null;
    }
  }

  Future<VaultApiResponse?> buySilver({
    required double weight,
    String? paymentMethod,
    String? otp,
  }) async {
    try {
      return await _repo.buySilver(
        BuyMetalRequest(weight: weight, paymentMethod: paymentMethod, otp: otp),
      );
    } catch (e) {
      debugPrint('Error buying silver: $e');
      return null;
    }
  }

  Future<VaultApiResponse?> sellSilver({
    required double weight,
    String? otp,
  }) async {
    try {
      return await _repo.sellSilver(SellMetalRequest(weight: weight, otp: otp));
    } catch (e) {
      debugPrint('Error selling silver: $e');
      return null;
    }
  }

  Future<VaultApiResponse?> addFund({
    required double amount,
    String? otp,
  }) async {
    try {
      return await _repo.addFund(AddFundRequest(amount: amount, otp: otp));
    } on ApiException {
      rethrow;
    } catch (e) {
      debugPrint('Error adding fund: $e');
      return null;
    }
  }

  Future<VaultApiResponse?> withdrawFund({
    required double amount,
    int? bankAccountId,
    String? otp,
  }) async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [VAULT CONTROLLER] withdrawFund called');
    debugPrint('║ Amount: $amount');
    debugPrint('║ BankAccountId: $bankAccountId');
    debugPrint('║ OTP: ${otp != null ? '${otp.substring(0, 2)}****' : 'null'}');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    try {
      final request = WithdrawFundRequest(
        amount: amount,
        bankAccountId: bankAccountId,
        otp: otp,
      );
      debugPrint('[VAULT CONTROLLER] Request JSON: ${request.toJson()}');

      final response = await _repo.withdrawFund(request);

      debugPrint(
        '[VAULT CONTROLLER] Response received - Success: ${response.success}, Message: ${response.message}',
      );
      return response;
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT CONTROLLER] Error withdrawing fund!');
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      return null;
    }
  }

  Future<PaymentOptionsResponse?> getPaymentOptions() async {
    try {
      return await _repo.getPaymentOptions();
    } catch (e) {
      debugPrint('Error loading payment options: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getBankAccounts() async {
    debugPrint('[VAULT CONTROLLER] Loading bank accounts...');
    try {
      final accounts = await _repo.getCustomerBankAccounts();
      debugPrint('[VAULT CONTROLLER] Bank accounts loaded: ${accounts.length}');
      return accounts;
    } catch (e, stackTrace) {
      debugPrint('[VAULT CONTROLLER] Error loading bank accounts: $e');
      debugPrint('[VAULT CONTROLLER] Stack trace: $stackTrace');
      return [];
    }
  }

  Future<VaultApiResponse?> checkPaymentStatus({
    required String trackId,
  }) async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [VAULT CONTROLLER] checkPaymentStatus called');
    debugPrint('║ TrackId: $trackId');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    try {
      final request = CheckPaymentStatusRequest(trackId: trackId);
      debugPrint('[VAULT CONTROLLER] Request JSON: ${request.toJson()}');
      debugPrint('[VAULT CONTROLLER] Calling repository checkPaymentStatus...');

      final response = await _repo.checkPaymentStatus(request);

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT CONTROLLER] Payment status response received');
      debugPrint('║ Success: ${response.success}');
      debugPrint('║ Payment Status: ${response.paymentStatus}');
      debugPrint('║ Message: ${response.message}');
      debugPrint('║ Transaction ID: ${response.transactionId}');
      debugPrint('║ Updated Balance: ${response.updatedBalance}');
      debugPrint('║ TrackId: ${response.trackId}');
      debugPrint('║ Payment URL: ${response.paymentUrl}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      return response;
    } catch (e, stackTrace) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [VAULT CONTROLLER] ❌ ERROR checking payment status!');
      debugPrint('║ TrackId: $trackId');
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      return null;
    }
  }
}

final vaultControllerProvider =
    StateNotifierProvider<VaultController, VaultState>((ref) {
      return VaultController(ref);
    });
