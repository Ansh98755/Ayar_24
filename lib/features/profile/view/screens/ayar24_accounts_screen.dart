import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/profile/controller/ayar24_accounts_controller.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Ayar24AccountsScreen extends ConsumerStatefulWidget {
  const Ayar24AccountsScreen({super.key});

  @override
  ConsumerState<Ayar24AccountsScreen> createState() =>
      _Ayar24AccountsScreenState();
}

class _Ayar24AccountsScreenState extends ConsumerState<Ayar24AccountsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(appSessionControllerProvider).valueOrNull;
      final loggedIn = session?.loggedIn ?? false;
      final hasToken = session?.authToken?.isNotEmpty ?? false;
      debugPrint(
        '[AYAR24_ACCOUNTS] Screen.initState - loggedIn: $loggedIn, hasToken: $hasToken, tokenLength: ${session?.authToken?.length ?? 0}',
      );
      if (loggedIn && hasToken) {
        debugPrint('[AYAR24_ACCOUNTS] Screen.initState - ✅ Calling load()');
        ref.read(ayar24AccountsControllerProvider.notifier).load();
      } else {
        debugPrint(
          '[AYAR24_ACCOUNTS] Screen.initState - ⚠️ Skipping load() - loggedIn: $loggedIn, hasToken: $hasToken',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionControllerProvider);
    final loggedIn = session.valueOrNull?.loggedIn ?? false;
    final hasToken = session.valueOrNull?.authToken?.isNotEmpty ?? false;
    debugPrint(
      '[AYAR24_ACCOUNTS] Screen.build() - loggedIn: $loggedIn, hasToken: $hasToken, tokenLength: ${session.valueOrNull?.authToken?.length ?? 0}, isLoading: ${session.isLoading}',
    );
    ref.listen<AsyncValue<AppSessionState>>(appSessionControllerProvider, (
      prev,
      next,
    ) {
      final prevLoggedIn = prev?.valueOrNull?.loggedIn ?? false;
      final prevHasToken = prev?.valueOrNull?.authToken?.isNotEmpty ?? false;
      final nextLoggedIn = next.valueOrNull?.loggedIn ?? false;
      final nextHasToken = next.valueOrNull?.authToken?.isNotEmpty ?? false;
      debugPrint(
        '[AYAR24_ACCOUNTS] Screen - Session changed - prev: loggedIn=$prevLoggedIn, hasToken=$prevHasToken | next: loggedIn=$nextLoggedIn, hasToken=$nextHasToken',
      );
      if (!prevLoggedIn && nextLoggedIn && nextHasToken) {
        debugPrint(
          '[AYAR24_ACCOUNTS] Screen - ✅ User logged in, calling load(force: true)',
        );
        ref.read(ayar24AccountsControllerProvider.notifier).load(force: true);
      }
    });

    if (!loggedIn || !hasToken) {
      debugPrint(
        '[AYAR24_ACCOUNTS] Screen - Showing login prompt - loggedIn: $loggedIn, hasToken: $hasToken',
      );
      return ProfileSectionScaffold(
        title: 'Ayar 24 Bank Accounts',
        iconAssetPath: 'assets/icons/profile/Ayar24accounts.png',
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  color: AyarTheme.gold.withOpacity(0.8),
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  'Please sign in to view Ayar24 bank accounts',
                  style: AyarTheme.title.copyWith(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'View the company bank details for transfers after signing in.',
                  style: AyarTheme.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                AyarButton(
                  label: 'Sign in',
                  expanded: false,
                  onPressed: _openLoginSheet,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final state = ref.watch(ayar24AccountsControllerProvider);
    final loading = state.loading && state.accounts.isEmpty;

    debugPrint(
      '[AYAR24_ACCOUNTS] Screen - Controller state - loading=$loading, itemsCount=${state.accounts.length}, hasLoaded=${state.hasLoaded}, requiresAuth=${state.requiresAuth}, error=${state.error}',
    );

    ref.listen(ayar24AccountsControllerProvider, (previous, next) {
      final shouldShowDialog =
          next.error != null &&
          next.error != previous?.error &&
          next.accounts.isNotEmpty;
      if (shouldShowDialog) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return ProfileSectionScaffold(
      title: 'Ayar 24 Bank Accounts',
      iconAssetPath: 'assets/icons/profile/Ayar24accounts.png',
      child: RefreshIndicator(
        color: AyarTheme.gold,
        onRefresh:
            () => ref
                .read(ayar24AccountsControllerProvider.notifier)
                .load(force: true),
        child: Builder(
          builder: (context) {
            if (loading) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: CircularProgressIndicator(
                            color: AyarTheme.gold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            if (state.requiresAuth && state.accounts.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _LoginPrompt(onLogin: _openLoginSheet),
                    ),
                  );
                },
              );
            }

            if (state.error != null && state.accounts.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _ErrorState(
                        message: state.error!,
                        onRetry:
                            () => ref
                                .read(ayar24AccountsControllerProvider.notifier)
                                .load(force: true),
                      ),
                    ),
                  );
                },
              );
            }

            if (state.accounts.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _EmptyState(),
                    ),
                  );
                },
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 32),
              itemBuilder: (context, index) {
                final account = state.accounts[index];
                return _AyarBankCard(account: account);
              },
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemCount: state.accounts.length,
            );
          },
        ),
      ),
    );
  }

  Future<void> _openLoginSheet() async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (!mounted || result == null) return;
    await ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    if (!mounted) return;
    ref.read(ayar24AccountsControllerProvider.notifier).load(force: true);
  }
}

class _AyarBankCard extends StatelessWidget {
  const _AyarBankCard({required this.account});

  final CompanyBankAccount account;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(
              account.bankName,
              style: AyarTheme.title.copyWith(
                fontSize: 20,
                color: AyarTheme.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Divider(color: Colors.white.withOpacity(0.05)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CopyableField(label: 'Bank:', value: account.bankName),
                _CopyableField(
                  label: 'Beneficiary Name:',
                  value: account.beneficiaryName,
                ),
                _CopyableField(
                  label: 'Account Number:',
                  value: account.accountNumber,
                ),
                _CopyableField(label: 'IBAN:', value: account.iban),
                _CopyableField(
                  label: 'Swift Code:',
                  value: account.swiftCode,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyableField extends StatelessWidget {
  const _CopyableField({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: SizedBox(
        height:
            44, // Fixed height to reduce vertical space between label and value
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AyarTheme.body.copyWith(
                      color: Colors.white54,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.1, // Tighter line height if desired
                    ),
                  ),
                  Text(
                    value,
                    style: AyarTheme.body.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w400,
                      height: 1.1, // Tighter line height if desired
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${label.replaceAll(':', '')} copied'),
                    duration: const Duration(milliseconds: 1200),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  'assets/icons/copy_icon.png',
                  width: 20,
                  height: 20,
                  color: Colors.white54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: AyarTheme.gold.withOpacity(0.8)),
            const SizedBox(height: 12),
            Text(
              'Please sign in to view Ayar24 bank accounts',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'View the company bank details for transfers after signing in.',
              style: AyarTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AyarButton(label: 'Sign in', expanded: false, onPressed: onLogin),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: AyarTheme.gold.withOpacity(0.8),
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load bank accounts',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AyarButton(label: 'Retry', expanded: false, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Oops!',
            style: AyarTheme.title.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'No Bank Accounts Found!',
            style: AyarTheme.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Icon(
            Icons.account_balance_outlined,
            size: 120,
            color: AyarTheme.gold.withOpacity(0.6),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Company bank accounts will appear here once available.',
              style: AyarTheme.body.copyWith(
                color: Colors.white54,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
