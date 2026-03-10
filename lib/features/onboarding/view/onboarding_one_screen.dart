import 'dart:math' as math;
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text; // Added for CustomPainter
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingOneScreen extends StatelessWidget {
  const OnboardingOneScreen({super.key});

  void _next(BuildContext context) {
    Navigator.of(context).pushNamed(AppRouter.onboardingTwo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: Stack(
        children: [
          // Background structure (unaffected)
          SafeArea(
            child: Builder(
              builder: (context) {
                final screenHeight = MediaQuery.of(context).size.height;
                final safeAreaTop = MediaQuery.of(context).padding.top;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF2B2929), Color(0xFF262424), Color(0xFF1D1B1B)],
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
          // Updated Content Panel with Gradient Border and 20.w Padding
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minWidth = math.min(340.0, constraints.maxWidth);
                final maxWidth = math.min(620.0, constraints.maxWidth);
                final width = (constraints.maxWidth * 0.96).clamp(minWidth, maxWidth).toDouble();
                final minHeight = math.min(520.0, constraints.maxHeight);
                final maxHeight = math.min(880.0, constraints.maxHeight);
                final height = (constraints.maxHeight * 0.94).clamp(minHeight, maxHeight).toDouble();
                final borderRadius = (width * 0.12).clamp(36.0, 60.0).toDouble();

                return Padding(
                  padding: EdgeInsets.all(20),
                  child: CustomPaint(
                    // Added Gradient Border Painter (1px White to Gold)
                    painter: GradientBorderPainter(
                      strokeWidth: 1.0,
                      borderRadius: borderRadius,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFFFFF), // White
                          Color(0xFFFBE896), // Gold
                        ],
                      ),
                    ),
                    child: Container(
                      width: width,
                      height: height,
                      padding: EdgeInsets.only(
                        left: 38.w,   // Updated Padding
                        right: 38.w,  // Updated Padding
                        top: 72.h,
                        bottom: 80.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(borderRadius),
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: 8.h),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const _OnboardingHeroCarousel(),
                                SizedBox(height: 24.h),
                                Text(
                                  "DISCOVER KUWAIT'S FIRST PLATFORM",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AyarTheme.primaryFontFamily,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20.h,
                                    letterSpacing: 22.sp * 0.04,
                                    height: 1.0,
                                    color: AyarTheme.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: 360.w),
                                  child: Text(
                                    'where you can buy stunning jewellery, invest in pure gold and manage it all in one place.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: AyarTheme.primaryFontFamily,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20.h,
                                      letterSpacing: 22.sp * 0.04,
                                      height: 1.0,
                                      color: AyarTheme.textPrimary.withOpacity(0.92),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          AyarButton(
                            label: 'Next',
                            variant: AyarButtonVariant.outline,
                            onPressed: () => _next(context),
                          ),
                          SizedBox(height: 8.h),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Top GIF (unaffected)
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = math.min(240.0, constraints.maxWidth * 0.55);
                return Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: 24.h),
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

/// Helper Painter for the 1px Gradient Border
class GradientBorderPainter extends CustomPainter {
  final double strokeWidth;
  final double borderRadius;
  final Gradient gradient;

  GradientBorderPainter({
    required this.strokeWidth,
    required this.borderRadius,
    required this.gradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..shader = gradient.createShader(rect);

    final RRect rRect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _OnboardingHeroCarousel extends StatelessWidget {
  const _OnboardingHeroCarousel();
  static const _backgroundGif = 'assets/gif/onboarding1.gif';

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = 20.w * 2; // Match the new 20.w padding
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