import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Privacy Policy',
      icon: Icons.privacy_tip_outlined,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ProfileSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final section in kPrivacySections) ...[
                Text(
                  section.title,
                  style: AyarTheme.title.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 6),
                for (final paragraph in section.paragraphs) ...[
                  Text(
                    paragraph,
                    style: AyarTheme.body.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
