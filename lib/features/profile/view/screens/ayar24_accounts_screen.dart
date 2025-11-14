import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class Ayar24AccountsScreen extends StatelessWidget {
  const Ayar24AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'Ayar24 Accounts',
      child: ProfilePlaceholder(
        message: 'Link your Ayar24 identities and manage permissions.',
      ),
    );
  }
}
