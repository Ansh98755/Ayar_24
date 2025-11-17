import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'About Us',
      icon: Icons.info_outline,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ProfileSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeader(title: 'Our Story'),
              const SizedBox(height: 12),
              for (final paragraph in kAboutUsParagraphs) ...[
                Text(
                  paragraph,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withOpacity(0.06),
          ),
          child: const Icon(Icons.star, color: AyarTheme.gold, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: AyarTheme.title.copyWith(fontSize: 18)),
        ),
      ],
    );
  }
}
