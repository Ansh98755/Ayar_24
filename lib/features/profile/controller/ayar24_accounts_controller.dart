import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/repository/ayar24_accounts_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Ayar24AccountsState {
  const Ayar24AccountsState({
    this.accounts = const [],
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.hasLoaded = false,
  });

  final List<CompanyBankAccount> accounts;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool hasLoaded;

  Ayar24AccountsState copyWith({
    List<CompanyBankAccount>? accounts,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? hasLoaded,
  }) {
    return Ayar24AccountsState(
      accounts: accounts ?? this.accounts,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class Ayar24AccountsController extends StateNotifier<Ayar24AccountsState> {
  Ayar24AccountsController(this._ref) : super(const Ayar24AccountsState());

  final Ref _ref;

  Ayar24AccountsRepository get _repo =>
      _ref.read(ayar24AccountsRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if ((state.loading && !force) || (state.hasLoaded && !force)) return;

    final sessionAsync = _ref.read(appSessionControllerProvider);
    final session = sessionAsync.valueOrNull;
    if (sessionAsync.isLoading && session == null) {
      state = state.copyWith(loading: true, requiresAuth: false, error: null);
      return;
    }

    final loggedIn = session?.loggedIn ?? false;
    final hasToken = session?.authToken?.isNotEmpty ?? false;
    if (!loggedIn || !hasToken) {
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        error: null,
        accounts: const <CompanyBankAccount>[],
        hasLoaded: true,
      );
      return;
    }

    state = state.copyWith(loading: true, error: null, requiresAuth: false);

    try {
      final accounts = await _repo.getCompanyBankAccounts();
      debugPrint(
        '[Ayar24AccountsController] Loaded ${accounts.length} accounts',
      );
      state = state.copyWith(
        accounts: accounts,
        loading: false,
        error: null,
        requiresAuth: false,
        hasLoaded: true,
      );
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      debugPrint('[Ayar24AccountsController] load error: $e');
      state = state.copyWith(
        loading: false,
        hasLoaded: true,
        requiresAuth: unauthorized,
        error: unauthorized ? null : e.toString(),
      );
    }
  }
}

final ayar24AccountsControllerProvider =
    StateNotifierProvider<Ayar24AccountsController, Ayar24AccountsState>((ref) {
      return Ayar24AccountsController(ref);
    });
