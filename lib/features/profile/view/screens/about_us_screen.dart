import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'About Us',
      iconAssetPath: 'assets/icons/profile/about_us.png',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title
            Text(
              'About Us',
              style: AyarTheme.title.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),
            // About content card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AyarTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with icon
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AyarTheme.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.star,
                          color: AyarTheme.gold,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Our Story',
                        style: AyarTheme.title.copyWith(
                          fontSize: 18,
                          color: AyarTheme.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Paragraphs
                  for (int i = 0; i < kAboutUsParagraphs.length; i++) ...[
                    Text(
                      kAboutUsParagraphs[i],
                      style: AyarTheme.body.copyWith(
                        color: Colors.white70,
                        height: 1.6,
                      ),
                    ),
                    if (i < kAboutUsParagraphs.length - 1)
                      const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
