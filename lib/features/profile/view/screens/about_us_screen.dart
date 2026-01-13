import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'About Us',
      iconAssetPath: 'assets/icons/profile/about_us.png',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(bottom: 32.h), // Responsive padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section title
            Text(
              'About Us',
              style: AyarTheme.title.copyWith(fontSize: 20.sp), // Increased from 18 to 20.sp
            ),
            SizedBox(height: 16.h), // Responsive spacing
            // About content card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.w), // Responsive padding
              decoration: BoxDecoration(
                color: AyarTheme.surface,
                borderRadius: BorderRadius.circular(16.r), // Responsive border radius
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with icon
                  Row(
                    children: [
                      Container(
                        width: 40.w, // Responsive width
                        height: 40.h, // Responsive height
                        decoration: BoxDecoration(
                          color: AyarTheme.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.r), // Responsive border radius
                        ),
                        child: Icon(
                          Icons.star,
                          color: AyarTheme.gold,
                          size: 20.w, // Responsive icon size
                        ),
                      ),
                      SizedBox(width: 12.w), // Responsive spacing
                      Text(
                        'Our Story',
                        style: AyarTheme.title.copyWith(
                          fontSize: 20.sp, // Increased from 18 to 20.sp
                          color: AyarTheme.gold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h), // Responsive spacing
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
                      SizedBox(height: 16.h), // Responsive spacing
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
