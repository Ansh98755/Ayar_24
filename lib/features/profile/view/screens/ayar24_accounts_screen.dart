import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/services.dart';

class Ayar24AccountsScreen extends StatelessWidget {
  const Ayar24AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Ayar 24 Bank Accounts',
      icon: Icons.account_balance_rounded,
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemBuilder: (context, index) {
          final account = kAyarBankAccounts[index];
          return ProfileSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.title,
                  style: AyarTheme.title.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 14),
                _CopyableRow(label: 'Bank', value: account.bankName),
                _CopyableRow(
                  label: 'Beneficiary Name',
                  value: account.beneficiary,
                ),
                _CopyableRow(
                  label: 'Account Number',
                  value: account.accountNumber,
                ),
                _CopyableRow(label: 'IBAN', value: account.iban),
                _CopyableRow(label: 'Swift Code', value: account.swiftCode),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemCount: kAyarBankAccounts.length,
      ),
    );
  }
}

class _CopyableRow extends StatelessWidget {
  const _CopyableRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AyarTheme.hint),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$label copied'),
                  duration: const Duration(milliseconds: 1200),
                ),
              );
            },
            icon: const Icon(Icons.copy, size: 20, color: AyarTheme.gold),
          ),
        ],
      ),
    );
  }
}
