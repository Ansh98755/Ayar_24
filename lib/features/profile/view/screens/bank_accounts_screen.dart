import 'package:ayar_app/features/profile/controller/bank_accounts_controller.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/view/widgets/bank_account_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_header.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BankAccountsScreen extends ConsumerStatefulWidget {
  const BankAccountsScreen({super.key});

  @override
  ConsumerState<BankAccountsScreen> createState() => _BankAccountsScreenState();
}

class _BankAccountsScreenState extends ConsumerState<BankAccountsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loggedIn =
          ref.read(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
      if (loggedIn) {
        ref.read(bankAccountsControllerProvider.notifier).load();
      }
    });
  }

  Future<void> _promptLogin(BuildContext context) async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (result == null) return;
    if (result.kycRequired) {
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRouter.kyc,
        arguments: KycArguments(phoneNumber: result.phoneNumber),
      );
      return;
    }
    await ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    await ref.read(bankAccountsControllerProvider.notifier).load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionControllerProvider);
    final loggedIn = session.valueOrNull?.loggedIn ?? false;
    if (!loggedIn) {
      return ProfileSectionScaffold(
        title: 'My Bank Accounts',
        iconAssetPath: 'assets/icons/profile/mybank_accounts.png',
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
                  'Please sign in to manage your bank accounts',
                  style: AyarTheme.title.copyWith(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Add, edit, or manage your bank accounts after signing in.',
                  style: AyarTheme.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                AyarButton(
                  label: 'Sign in',
                  expanded: false,
                  onPressed: () => _promptLogin(context),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final state = ref.watch(bankAccountsControllerProvider);
    ref.listen(bankAccountsControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return ProfileSectionScaffold(
      title: 'My Bank Accounts',
      iconAssetPath: 'assets/icons/profile/mybank_accounts.png',
      actions: [
        ProfileCircleButton(
          assetPath: 'assets/icons/add_bank_account.png',
          tooltip: 'Add Bank Account',
          onTap: () => _openSheet(context),
        ),
      ],
      child: Builder(
        builder: (context) {
          // Show loading only when loading and no accounts exist
          if (state.loading && state.accounts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AyarTheme.gold),
            );
          }

          // Show empty state ONLY when accounts list is empty (and not loading)
          if (state.accounts.isEmpty) {
            return RefreshIndicator(
              color: AyarTheme.gold,
              onRefresh:
                  () => ref
                      .read(bankAccountsControllerProvider.notifier)
                      .load(force: true),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _BankEmptyState(onAdd: () => _openSheet(context)),
                    ),
                  );
                },
              ),
            );
          }

          // Show bank accounts list when accounts exist
          return RefreshIndicator(
            color: AyarTheme.gold,
            onRefresh:
                () => ref
                    .read(bankAccountsControllerProvider.notifier)
                    .load(force: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                // Bank account cards
                ...state.accounts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final account = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < state.accounts.length - 1 ? 16 : 0,
                    ),
                    child: _BankAccountCard(
                      account: account,
                      onEdit: () => _openSheet(context, account: account),
                      onSetDefault:
                          () => ref
                              .read(bankAccountsControllerProvider.notifier)
                              .setDefault(account.id),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openSheet(BuildContext context, {BankAccount? account}) {
    BankAccountBottomSheet.show(context, account: account);
  }
}

class _BankAccountCard extends StatelessWidget {
  const _BankAccountCard({
    required this.account,
    required this.onEdit,
    required this.onSetDefault,
  });

  final BankAccount account;
  final VoidCallback onEdit;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Account Holder and Bank (with Edit button)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Holder
              Expanded(
                child: _LabeledValue(
                  label: 'Account Holder',
                  value: account.accountHolderName,
                ),
              ),
              const SizedBox(width: 12),
              // Bank with Edit button
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _LabeledValue(
                        label: 'Bank',
                        value: account.bankName,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: TextButton(
                        onPressed: onEdit,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.08),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Edit',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Bottom Row: Account No. and IBAN (with Radio button)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account No.
              Expanded(
                child: _LabeledValue(
                  label: 'Account No.',
                  value: account.accountNumber,
                ),
              ),
              const SizedBox(width: 12),
              // IBAN with Radio button
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _LabeledValue(label: 'IBAN', value: account.iban),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _DefaultIndicator(
                        active: account.isDefault,
                        onTap: onSetDefault,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label: Reduced font size for single line
        Text(
          label,
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 18,
            height: 1.0,
            letterSpacing: 0,
            color: Colors.white54,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        // Value: Reduced font size for single line
        Text(
          value,
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 21,
            height: 1.0,
            letterSpacing: 0,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _DefaultIndicator extends StatelessWidget {
  const _DefaultIndicator({required this.active, this.onTap});

  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? AyarTheme.gold : Colors.transparent,
          border: Border.all(
            color: active ? AyarTheme.gold : Colors.white38,
            width: 2,
          ),
        ),
      ),
    );
  }
}

class _BankEmptyState extends StatelessWidget {
  const _BankEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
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
          'No Bank Account Found!',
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
          child: AyarButton(
            label: 'Add Bank Accounts',
            onPressed: onAdd,
            expanded: true,
          ),
        ),
      ],
    );
  }
}
