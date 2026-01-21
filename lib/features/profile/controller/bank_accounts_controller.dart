import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/repository/bank_account_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BankAccountsState {
  const BankAccountsState({
    this.accounts = const [],
    this.companyBanks = const [],
    this.banks = const [],
    this.loading = false,
    this.loadingBanks = false,
    this.saving = false,
    this.error,
    this.hasLoaded = false,
  });

  final List<BankAccount> accounts;
  final List<CompanyBankAccount> companyBanks;
  final List<Bank> banks;
  final bool loading;
  final bool loadingBanks;
  final bool saving;
  final String? error;
  final bool hasLoaded;

  BankAccountsState copyWith({
    List<BankAccount>? accounts,
    List<CompanyBankAccount>? companyBanks,
    List<Bank>? banks,
    bool? loading,
    bool? loadingBanks,
    bool? saving,
    Object? error = _sentinel,
    bool? hasLoaded,
  }) {
    return BankAccountsState(
      accounts: accounts ?? this.accounts,
      companyBanks: companyBanks ?? this.companyBanks,
      banks: banks ?? this.banks,
      loading: loading ?? this.loading,
      loadingBanks: loadingBanks ?? this.loadingBanks,
      saving: saving ?? this.saving,
      error: identical(error, _sentinel) ? this.error : error as String?,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class BankAccountsController extends StateNotifier<BankAccountsState> {
  BankAccountsController(this._ref) : super(const BankAccountsState());

  final Ref _ref;

  BankAccountRepository get _repo => _ref.read(bankAccountRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if (state.loading || (state.hasLoaded && !force)) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final accounts = await _repo.getBankAccounts();
      state = state.copyWith(
        loading: false,
        accounts: accounts,
        hasLoaded: true,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> loadBanks() async {
    if (state.loadingBanks || state.banks.isNotEmpty) return;
    state = state.copyWith(loadingBanks: true, error: null);
    try {
      final banks = await _repo.getAllBanks();
      state = state.copyWith(banks: banks, loadingBanks: false);
    } catch (e) {
      state = state.copyWith(loadingBanks: false, error: e.toString());
    }
  }

  Future<bool> save({
    int? id,
    required int bankId,
    required String accountHolderName,
    required String accountNumber,
    required String iban,
    required String swiftCode,
  }) async {
    if (state.saving) return false;
    state = state.copyWith(saving: true, error: null);
    try {
      final account =
          id == null
              ? await _repo.addAccount(
                bankId: bankId,
                accountHolderName: accountHolderName,
                accountNumber: accountNumber,
                iban: iban,
                swiftCode: swiftCode,
              )
              : await _repo.updateAccount(
                id: id,
                bankId: bankId,
                accountHolderName: accountHolderName,
                accountNumber: accountNumber,
                iban: iban,
                swiftCode: swiftCode,
              );
      final updated = List<BankAccount>.from(state.accounts);
      final idx = updated.indexWhere((a) => a.id == account.id);
      if (idx >= 0) {
        updated[idx] = account;
      } else {
        updated.insert(0, account);
      }
      state = state.copyWith(accounts: updated, saving: false);
      return true;
    } catch (e) {
      state = state.copyWith(saving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> delete(int id) async {
    if (state.saving) return false;
    state = state.copyWith(saving: true, error: null);
    try {
      await _repo.deleteAccount(id);
      state = state.copyWith(
        accounts: state.accounts.where((a) => a.id != id).toList(),
        saving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(saving: false, error: e.toString());
      return false;
    }
  }

  Future<bool> setDefault(int id) async {
    if (state.saving) return false;
    state = state.copyWith(saving: true, error: null);
    try {
      await _repo.setDefault(id);
      final updated =
          state.accounts.map((a) {
            if (a.id == id) {
              return BankAccount(
                id: a.id,
                customerId: a.customerId,
                bankId: a.bankId,
                bankName: a.bankName,
                accountHolderName: a.accountHolderName,
                accountNumber: a.accountNumber,
                iban: a.iban,
                swiftCode: a.swiftCode,
                isDefault: true,
              );
            }
            return BankAccount(
              id: a.id,
              customerId: a.customerId,
              bankId: a.bankId,
              bankName: a.bankName,
              accountHolderName: a.accountHolderName,
              accountNumber: a.accountNumber,
              iban: a.iban,
              swiftCode: a.swiftCode,
              isDefault: false,
            );
          }).toList();
      state = state.copyWith(accounts: updated, saving: false);
      return true;
    } catch (e) {
      state = state.copyWith(saving: false, error: e.toString());
      return false;
    }
  }
}

final bankAccountsControllerProvider =
    StateNotifierProvider<BankAccountsController, BankAccountsState>((ref) {
      return BankAccountsController(ref);
    });
