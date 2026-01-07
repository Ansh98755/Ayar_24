import 'package:ayar_app/features/profile/controller/ayar24_accounts_controller.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/api_error_dialog.dart';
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
      ref.read(ayar24AccountsControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ayar24AccountsControllerProvider);
    
    ref.listen(ayar24AccountsControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return ProfileSectionScaffold(
      title: 'Ayar 24 Bank Accounts',
      iconAssetPath: 'assets/icons/profile/Ayar24accounts.png',
      child: state.loading && state.accounts.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AyarTheme.gold),
            )
          : RefreshIndicator(
              color: AyarTheme.gold,
              onRefresh: () => ref
                  .read(ayar24AccountsControllerProvider.notifier)
                  .load(force: true),
              child: state.accounts.isEmpty
                  ? LayoutBuilder(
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
                    )
                  : ListView.separated(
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
                    ),
            ),
    );
  }
}

class _AyarBankCard extends StatelessWidget {
  const _AyarBankCard({required this.account});

  final CompanyBankAccount account;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gold header with bank name
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AyarTheme.gold.withOpacity(0.15),
            ),
            child: Text(
              account.bankName,
              style: AyarTheme.title.copyWith(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Card body with fields
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CopyableField(
                  label: 'Bank:',
                  value: account.bankName,
                ),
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
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 15,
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
              child: Icon(
                Icons.copy_outlined,
                size: 20,
                color: Colors.white54,
              ),
            ),
          ),
        ],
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
