import 'package:ayar_app/features/profile/controller/bank_accounts_controller.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/view/widgets/bank_account_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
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
        icon: Icons.account_balance_outlined,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Login required to view bank accounts.',
                style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
              ),
              const SizedBox(height: 12),
              AyarButton(
                label: 'Login',
                onPressed: () => _promptLogin(context),
              ),
            ],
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
      icon: Icons.account_balance_outlined,
      actions: [
        ProfileCircleButton(
          icon: Icons.add,
          tooltip: 'Add Bank Account',
          onTap: () => _openSheet(context),
        ),
      ],
      child: state.loading && state.accounts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () =>
                  ref.read(bankAccountsControllerProvider.notifier).load(
                        force: true,
                      ),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.only(bottom: 32),
                itemBuilder: (context, index) {
                  if (state.accounts.isEmpty) {
                    return const ProfileEmptyState(
                      title: 'Oops! No Bank Account Found!',
                    );
                  }
                  final account = state.accounts[index];
                  return ProfileSectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _LabeledValue(
                                    label: 'Account Holder',
                                    value: account.accountHolderName,
                                  ),
                                  const SizedBox(height: 10),
                                  _LabeledValue(
                                    label: 'Account No.',
                                    value: account.accountNumber,
                                  ),
                                  const SizedBox(height: 10),
                                  _LabeledValue(
                                    label: 'Bank',
                                    value: account.bankName,
                                  ),
                                  const SizedBox(height: 10),
                                  _LabeledValue(
                                    label: 'IBAN',
                                    value: account.iban,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                TextButton(
                                  onPressed: () => _openSheet(
                                    context,
                                    account: account,
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withOpacity(0.08),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Edit'),
                                ),
                                const SizedBox(height: 20),
                                _DefaultIndicator(
                                  active: account.isDefault,
                                  onTap: () => ref
                                      .read(
                                        bankAccountsControllerProvider.notifier,
                                      )
                                      .setDefault(account.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 18),
                itemCount: state.accounts.isEmpty ? 1 : state.accounts.length,
              ),
            ),
    );
  }

  void _openSheet(BuildContext context, {BankAccount? account}) {
    BankAccountBottomSheet.show(context, account: account);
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
      children: [
        Text(label, style: AyarTheme.hint),
        const SizedBox(height: 4),
        Text(value, style: AyarTheme.body.copyWith(color: Colors.white)),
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
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? AyarTheme.gold : Colors.white24,
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AyarTheme.gold : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
