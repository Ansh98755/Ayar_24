import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/repository/bank_account_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Ayar24AccountsState {
  const Ayar24AccountsState({
    this.accounts = const [],
    this.loading = false,
    this.error,
    this.hasLoaded = false,
  });

  final List<CompanyBankAccount> accounts;
  final bool loading;
  final String? error;
  final bool hasLoaded;

  Ayar24AccountsState copyWith({
    List<CompanyBankAccount>? accounts,
    bool? loading,
    Object? error = _sentinel,
    bool? hasLoaded,
  }) {
    return Ayar24AccountsState(
      accounts: accounts ?? this.accounts,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class Ayar24AccountsController extends StateNotifier<Ayar24AccountsState> {
  Ayar24AccountsController(this._ref) : super(const Ayar24AccountsState());

  final Ref _ref;

  BankAccountRepository get _repo => _ref.read(bankAccountRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if (state.loading || (state.hasLoaded && !force)) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final accounts = await _repo.getCompanyBanks();
      state = state.copyWith(
        loading: false,
        accounts: accounts,
        hasLoaded: true,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
}

final ayar24AccountsControllerProvider =
    StateNotifierProvider<Ayar24AccountsController, Ayar24AccountsState>((ref) {
  return Ayar24AccountsController(ref);
});

