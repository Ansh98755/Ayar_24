import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'Info',
      child: ProfilePlaceholder(
        message: 'Access FAQs, contact details, and app information.',
      ),
    );
  }
}
