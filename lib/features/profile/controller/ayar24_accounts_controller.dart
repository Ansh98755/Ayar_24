import 'dart:convert';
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
    debugPrint(
      '[AYAR24_ACCOUNTS] Controller.load() called - force: $force, currentState: loading=${state.loading}, hasLoaded=${state.hasLoaded}, accountsCount=${state.accounts.length}',
    );

    if ((state.loading && !force) || (state.hasLoaded && !force)) {
      debugPrint(
        '[AYAR24_ACCOUNTS] Controller.load() skipped - already loading or loaded (force=$force)',
      );
      return;
    }

    final session = _ref.read(appSessionControllerProvider).valueOrNull;
    debugPrint(
      '[AYAR24_ACCOUNTS] Session check - loggedIn: ${session?.loggedIn}, hasToken: ${session?.authToken != null && session!.authToken!.isNotEmpty}, tokenLength: ${session?.authToken?.length ?? 0}',
    );
    
    if (session == null || !session.loggedIn) {
      debugPrint(
        '[AYAR24_ACCOUNTS] ❌ Auth failed - session null or not logged in',
      );
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        error: null,
        accounts: const <CompanyBankAccount>[],
        hasLoaded: true,
      );
      return;
    }

    // Log token details for debugging
    if (session.authToken != null) {
      final token = session.authToken!;
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = parts[1];
          final normalized = base64.normalize(payload);
          final decoded = utf8.decode(base64.decode(normalized));
          final payloadMap = json.decode(decoded) as Map<String, dynamic>;
          debugPrint(
            '[AYAR24_ACCOUNTS] Token payload - CustomerId: ${payloadMap['CustomerId']}, exp: ${payloadMap['exp']}, roles: ${payloadMap['http://schemas.microsoft.com/ws/2008/06/identity/claims/role']}',
          );
        }
      } catch (e) {
        debugPrint('[AYAR24_ACCOUNTS] Could not decode token: $e');
      }
    }

    debugPrint('[AYAR24_ACCOUNTS] ✅ Auth passed, starting API call');
    state = state.copyWith(loading: true, error: null, requiresAuth: false);

    try {
      debugPrint('[AYAR24_ACCOUNTS] Calling repository.getCompanyBankAccounts()');
      final accounts = await _repo.getCompanyBankAccounts();
      debugPrint(
        '[AYAR24_ACCOUNTS] ✅ Successfully loaded ${accounts.length} accounts',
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
      debugPrint('[AYAR24_ACCOUNTS] ❌ load error: $e');
      if (e is ApiException) {
        debugPrint(
          '[AYAR24_ACCOUNTS] ApiException - statusCode: ${e.statusCode}, message: ${e.message}',
        );
      }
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
