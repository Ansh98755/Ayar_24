import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final country = ref.watch(countryControllerProvider).selected;
    return ProfileSectionScaffold(
      title: 'My Profile',
      icon: Icons.person_outline,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: const AssetImage(
                      'assets/icons/ayar_logo.png',
                    ),
                    backgroundColor: Colors.white.withOpacity(0.05),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nasser Essa Zaid AlAttar',
                    style: AyarTheme.title.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tier 2 Verified',
                    style: AyarTheme.body.copyWith(color: AyarTheme.gold),
                  ),
                  const SizedBox(height: 20),
                  const ProfileDotDivider(),
                  const SizedBox(height: 24),
                  const ProfileInfoField(
                    label: 'Full Name',
                    value: 'Nasser Essa Zaid AlAttar',
                  ),
                  const SizedBox(height: 16),
                  ProfileInfoField(
                    label: 'Phone Number',
                    value: '${country.displayDialCode} 12345678',
                    leading: const CountrySelector(enableSelection: false),
                  ),
                  const SizedBox(height: 16),
                  const ProfileInfoField(
                    label: 'Contact',
                    value: 'mhakimkwt@gmail.com',
                  ),
                  const SizedBox(height: 16),
                  const ProfileInfoField(
                    label: 'Civil ID Number',
                    value: '1234567891234',
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Civil ID',
                      style: AyarTheme.hint.copyWith(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF404040), Color(0xFF333333)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Civil ID Preview',
                          style: AyarTheme.body.copyWith(
                            color: Colors.white70,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
