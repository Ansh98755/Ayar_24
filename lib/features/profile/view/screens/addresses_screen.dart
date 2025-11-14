import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'Addresses',
      child: ProfilePlaceholder(
        message: 'Manage delivery and billing addresses.',
      ),
    );
  }
}
