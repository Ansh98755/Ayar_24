import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/delegate_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_header.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class DeliveryDelegatesScreen extends StatelessWidget {
  const DeliveryDelegatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Delivery Delegates',
      icon: Icons.local_shipping_outlined,
      actions: [
        ProfileCircleButton(
          icon: Icons.person_add_alt_1,
          tooltip: 'Add Delegate',
          onTap: () {},
        ),
      ],
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemBuilder: (context, index) {
          if (index == kDeliveryDelegates.length) {
            return const ProfileEmptyState(
              title: 'Oops! No Bank Account Found!',
              message: 'Start by adding a delegate to handle deliveries.',
            );
          }
          final delegate = kDeliveryDelegates[index];
          return ProfileSectionCard(
            onTap: () => _editDelegate(context, delegate),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withOpacity(0.08),
                  ),
                  child: Icon(Icons.badge, color: AyarTheme.gold),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delegate Name', style: AyarTheme.hint),
                      Text(
                        delegate.name,
                        style: AyarTheme.body.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Text('Contact', style: AyarTheme.hint),
                      Text(
                        delegate.contact,
                        style: AyarTheme.body.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _editDelegate(context, delegate),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.08),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Edit'),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemCount: kDeliveryDelegates.length + 1,
      ),
    );
  }

  void _editDelegate(BuildContext context, DeliveryDelegateInfo delegate) {
    DelegateBottomSheet.show(
      context,
      name: delegate.name,
      contact: delegate.contact,
    );
  }
}
