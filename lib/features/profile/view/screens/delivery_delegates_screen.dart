import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter/material.dart';

class DeliveryDelegatesScreen extends StatelessWidget {
  const DeliveryDelegatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileSectionScaffold(
      title: 'Delivery Delegates',
      child: ProfilePlaceholder(
        message: 'Authorize trusted delegates for pickups and deliveries.',
      ),
    );
  }
}
