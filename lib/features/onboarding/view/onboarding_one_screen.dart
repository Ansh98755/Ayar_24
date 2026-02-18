import 'dart:math' as math;

import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingOneScreen extends StatelessWidget {
  const OnboardingOneScreen({super.key});

  void _next(BuildContext context) {
    Navigator.of(context).pushNamed(AppRouter.onboardingTwo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AyarTheme.charcoal, // Always charcoal to match other screens
      body: Stack(
        children: [
          // Background image covering full screen width and height (from SafeArea start)
          SafeArea(
            child: Builder(
              builder: (context) {
                final screenWidth = MediaQuery.of(context).size.width;
                final screenHeight = MediaQuery.of(context).size.height;
                final safeAreaTop = MediaQuery.of(context).padding.top;

                if (kDebugMode) {
                  print('[OnboardingOneScreen] Rendering gradient background');
                  print(
                    '[OnboardingOneScreen] Screen size: ${screenWidth}x${screenHeight}, SafeArea top: $safeAreaTop',
                  );
                }

                return Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF2B2929),
                              Color(0xFF262424),
                              Color(0xFF1D1B1B),
                            ],
                            stops: [0.0, 0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: (screenHeight - safeAreaTop) * 0.6,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AyarTheme.gold.withOpacity(0.0),
                                AyarTheme.gold.withOpacity(0.18),
                                AyarTheme.gold.withOpacity(0.32),
                              ],
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Content above background
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minWidth = math.min(340.0, constraints.maxWidth);
                final maxWidth = math.min(620.0, constraints.maxWidth);
                final width =
                    (constraints.maxWidth * 0.96)
                        .clamp(minWidth, maxWidth)
                        .toDouble();
                final minHeight = math.min(520.0, constraints.maxHeight);
                final maxHeight = math.min(880.0, constraints.maxHeight);
                final height =
                    (constraints.maxHeight * 0.94)
                        .clamp(minHeight, maxHeight)
                        .toDouble();
                final borderRadius =
                    (width * 0.12).clamp(36.0, 60.0).toDouble();
                const bodyText =
                    'where you can buy stunning jewellery, invest in pure gold and manage it all in one place.';
                final titleStyle = TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 22.sp, // Increased from 20 to 22.sp for better visibility
                  letterSpacing: 22.sp * 0.04, // Responsive letter spacing
                  height: 1.0,
                  color: AyarTheme.textPrimary,
                );
                final bodyStyle = TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 22.sp, // Increased from 20 to 22.sp for better visibility
                  letterSpacing: 22.sp * 0.04, // Responsive letter spacing
                  height: 1.0,
                  color: AyarTheme.textPrimary.withOpacity(0.92),
                );
                return Center(
                  child: Container(
                    width: width,
                    height: height,
                    padding: EdgeInsets.only(
                      left: 22.w,
                      right: 22.w,
                      top: 28.h,
                      bottom: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(borderRadius),
                    ),
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(borderRadius),
                      border: Border.all(
                        color: AyarTheme.gold.withOpacity(0.55),
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 8.h), // Responsive spacing
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const _OnboardingHeroCarousel(),
                              SizedBox(height: 24.h), // Responsive spacing
                              Text(
                                "DISCOVER KUWAIT'S FIRST PLATFORM",
                                textAlign: TextAlign.center,
                                style: titleStyle,
                              ),
                              SizedBox(height: 12.h), // Responsive spacing
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 360.w), // Responsive max width
                                child: Text(
                                  bodyText,
                                  textAlign: TextAlign.center,
                                  style: bodyStyle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h), // Responsive spacing
                        AyarButton(
                          label: 'Next',
                          variant: AyarButtonVariant.outline,
                          onPressed: () => _next(context),
                        ),
                        SizedBox(height: 8.h), // Responsive spacing
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = math.min(240.0, constraints.maxWidth * 0.55);
                return Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: 24.h), // Responsive padding
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: Image.asset(
                        'assets/gif/GoldCoinBox02.gif',
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingHeroCarousel extends StatelessWidget {
  const _OnboardingHeroCarousel();

  static const _backgroundGif = 'assets/gif/onboarding1.gif';

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = 22.w * 2; // Match container's left + right padding
    return LayoutBuilder(
      builder: (context, constraints) {
        final heroHeight = math.min(420.0, screenHeight * 0.45);
        final heroWidth = constraints.maxWidth + horizontalPadding;
        return SizedBox(
          height: heroHeight,
          width: double.infinity,
          child: OverflowBox(
            alignment: Alignment.center,
            minWidth: heroWidth,
            maxWidth: heroWidth,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _backgroundGif,
                  fit: BoxFit.cover,
                  width: heroWidth,
                  height: heroHeight,
                  alignment: Alignment.center,
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AyarTheme.gold.withOpacity(0.0),
                          AyarTheme.gold.withOpacity(0.18),
                          AyarTheme.gold.withOpacity(0.32),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
