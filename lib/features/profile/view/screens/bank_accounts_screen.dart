import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class BankAccountsScreen extends StatelessWidget {
  const BankAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'My Bank Accounts',
      child: ProfilePlaceholder(
        message: 'Add or edit the bank accounts you use for settlements.',
      ),
    );
  }
}
