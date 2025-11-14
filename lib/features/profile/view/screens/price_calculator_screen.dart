import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class PriceCalculatorScreen extends StatelessWidget {
  const PriceCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'Price Calculator',
      child: ProfilePlaceholder(
        message: 'Simulate buy or sell quotes with live market data.',
      ),
    );
  }
}
