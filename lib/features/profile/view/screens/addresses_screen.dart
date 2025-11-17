import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/address_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_header.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Addresses',
      icon: Icons.location_on_outlined,
      actions: [
        ProfileCircleButton(
          icon: Icons.add_location_alt_outlined,
          tooltip: 'Add Address',
          onTap: () => AddressBottomSheet.show(context),
        ),
      ],
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemBuilder: (context, index) {
          if (index == kProfileAddresses.length) {
            return const ProfileEmptyState(title: 'Oops! No Addresses Found!');
          }
          final address = kProfileAddresses[index];
          return ProfileSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        address.label,
                        style: AyarTheme.title.copyWith(fontSize: 16),
                      ),
                    ),
                    _SquareIndicator(active: address.isDefault),
                  ],
                ),
                const SizedBox(height: 12),
                _AddressLine(label: 'Name', value: address.name),
                const SizedBox(height: 6),
                _AddressLine(label: 'Phone', value: address.phone),
                const SizedBox(height: 12),
                for (final line in address.addressLines) ...[
                  Text(
                    line,
                    style: AyarTheme.body.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    _AddressButton(
                      label: 'Edit',
                      onTap:
                          () => AddressBottomSheet.show(
                            context,
                            address: address,
                          ),
                    ),
                    const Spacer(),
                    _AddressButton(
                      label: 'Remove Address',
                      filled: false,
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemCount: kProfileAddresses.length + 1,
      ),
    );
  }
}

class _AddressLine extends StatelessWidget {
  const _AddressLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: context.l10n.translateSpan(
        TextSpan(
          style: AyarTheme.body.copyWith(color: Colors.white),
          children: [
            TextSpan(
              text: '$label: ',
              style: AyarTheme.body.copyWith(
                color: AyarTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _SquareIndicator extends StatelessWidget {
  const _SquareIndicator({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active ? AyarTheme.gold : Colors.white24,
          width: 2,
        ),
      ),
      child:
          active
              ? const Icon(Icons.check, color: AyarTheme.gold, size: 18)
              : null,
    );
  }
}

class _AddressButton extends StatelessWidget {
  const _AddressButton({
    required this.label,
    required this.onTap,
    this.filled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = filled ? AyarTheme.gold : Colors.white.withOpacity(0.1);
    final textColor = filled ? AyarTheme.charcoal : Colors.white;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        style: AyarTheme.body.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
