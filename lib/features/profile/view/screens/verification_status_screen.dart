import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'Verification Status',
      child: ProfilePlaceholder(
        message: 'Upload documents and monitor your tier progress.',
      ),
    );
  }
}
