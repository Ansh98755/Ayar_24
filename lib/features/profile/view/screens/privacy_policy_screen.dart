import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Privacy Policy',
      iconAssetPath: 'assets/icons/profile/privacy_policy.png',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title
            Text(
              'Privacy Policy',
              style: AyarTheme.title.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 16),
            // Content card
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
                  for (int i = 0; i < kPrivacySections.length; i++) ...[
                    // Section header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AyarTheme.gold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: AyarTheme.body.copyWith(
                                color: AyarTheme.gold,
                                fontWeight: FontWeight.w600,
                                fontSize: 18.sp, // Increased from 14 to 18.sp for better visibility
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            kPrivacySections[i].title,
                            style: AyarTheme.title.copyWith(
                              fontSize: 16,
                              color: AyarTheme.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Section paragraphs
                    Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final paragraph in kPrivacySections[i].paragraphs)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                paragraph,
                                style: AyarTheme.body.copyWith(
                                  color: Colors.white70,
                                  height: 1.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (i < kPrivacySections.length - 1) ...[
                      const SizedBox(height: 16),
                      Divider(
                        color: Colors.white.withOpacity(0.05),
                        height: 1,
                      ),
                      const SizedBox(height: 16),
                    ],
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
