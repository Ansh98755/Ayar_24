import 'dart:math' as math;

import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/star_pattern_background.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  AppLang _selected = AppLang.en;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(languageControllerProvider);
  }

  void _goNext() {
    ref.read(languageControllerProvider.notifier).select(_selected);
    Navigator.of(context).pushNamed(AppRouter.onboardingOne);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: StarPatternBackground(
        gradientColors: const [Color(0xFF302F2F), Color(0xFF191817)],
        patternColor: AyarTheme.gold.withOpacity(0.08),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minWidth = math.min(340.0, constraints.maxWidth);
              final maxWidth = math.min(620.0, constraints.maxWidth);
              final panelWidth =
                  (constraints.maxWidth * 0.96)
                      .clamp(minWidth, maxWidth)
                      .toDouble();
              final minHeight = math.min(520.0, constraints.maxHeight);
              final maxHeight = math.min(880.0, constraints.maxHeight);
              final panelHeight =
                  (constraints.maxHeight * 0.94)
                      .clamp(minHeight, maxHeight)
                      .toDouble();
              final borderRadius =
                  (panelWidth * 0.12).clamp(36.0, 60.0).toDouble();
              return Padding(
                padding: EdgeInsets.all(20),
                child: CustomPaint(
                  painter: GradientBorderPainter(
                  strokeWidth: 1.0, // 1px as requested
                  borderRadius: borderRadius,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFFFF), // White from your image
                      Color(0xFFFBE896), // Gold from your image
                    ],
                  ),
                ),
                child: Container(
                  width: panelWidth,
                  height: panelHeight,
                  padding: EdgeInsets.only(
                    left: 38.w,   // Updated padding
                    right: 38.w,  // Updated padding
                    top: 72.h,
                    bottom: 80.h,
                  ),
                  decoration: AyarTheme.panelDecoration(
                    borderRadius: borderRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF2A2727).withOpacity(0.82),
                        const Color(0xFF151211).withOpacity(0.94),
                      ],
                    ),
                  ), // Removed the old .copyWith(border: ...)
                  child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Calculate responsive spacing based on available height
                        final availableHeight = constraints.maxHeight;
                        final isCompact = availableHeight < 600;
                        final isVeryCompact = availableHeight < 520;
                  
                        // Responsive spacing
                        final welcomeSpacing =
                            isVeryCompact ? 16.0 : (isCompact ? 22.0 : 30.0);
                        final logoSpacing =
                            isVeryCompact ? 16.0 : (isCompact ? 20.0 : 24.0);
                        final textSpacing = isVeryCompact ? 4.0 : 6.0;
                        final arabicSpacing =
                            isVeryCompact ? 16.0 : (isCompact ? 22.0 : 30.0);
                        final bottomSpacing =
                            isVeryCompact ? 40.0 : (isCompact ? 60.0 : 120.0);
                  
                        return Column(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    fit: FlexFit.loose,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // "WELCOME TO" - Sakkal Majalla, 700, 24px, 17% letter-spacing, uppercase
                                        Text(
                                          'WELCOME TO',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily:
                                                AyarTheme.primaryFontFamily,
                                            fontWeight: FontWeight.w700,
                                            fontSize:
                                                24.h, // Increased from 24 to 26.sp for better visibility
                                            letterSpacing:
                                                26.sp *
                                                0.17, // 17% letter spacing
                                            height: 1.0, // 100% line-height
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: welcomeSpacing),
                                        const _AyarLogo(),
                                        SizedBox(height: logoSpacing),
                                        // "In what language would like to experience the" - Sakkal Majalla, 400, 22px, 4% letter-spacing
                                        Text(
                                          'In what language would like to experience the',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontFamily:
                                                AyarTheme.primaryFontFamily,
                                            fontWeight: FontWeight.w400,
                                            fontSize:
                                                22.h, // Increased from 22 to 24.sp for better visibility
                                            letterSpacing:
                                                24.sp * 0.02, // 4% letter spacing
                                            height: 1.0, // 100% line-height
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 12.h),
                                        // "WORLD OF GOLD?" - Sakkal Majalla, 700, 22px, 4% letter-spacing
                                        Text(
                                          'WORLD OF GOLD?',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontFamily:
                                                AyarTheme.primaryFontFamily,
                                            fontWeight: FontWeight.w700,
                                            fontSize:
                                                22.h, // Increased from 22 to 24.sp for better visibility
                                            letterSpacing:
                                                24.sp * 0.04, // 4% letter spacing
                                            height: 1.0, // 100% line-height
                                            color: AyarTheme.gold,
                                          ),
                                        ),
                                        SizedBox(height: 25.h),
                                        // Arabic text - Swissra-Normal/Bold, 18px, 30px line-height
                                        Text.rich(
                                          TextSpan(
                                            style: TextStyle(
                                              // Swissra-Normal fallback to system Arabic font
                                              fontFamily:
                                                  null, // Use system font for Arabic
                                              fontWeight: FontWeight.w400,
                                              fontSize: 24.sp,
                                              height: 30 / 20,
                                              letterSpacing: 0,
                                            ),
                                            children: [
                                              TextSpan(
                                                text: 'بأي لغة أرغب في تجربة ',
                                                style: TextStyle(
                                                  fontWeight:
                                                      FontWeight
                                                          .w400, // Swissra-Normal
                                                  fontSize: 18.h,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                          textAlign: TextAlign.center,
                                          translate: false,
                                        ),
                                        SizedBox(
                                          height: 2,
                                        ), // Give some space between the two lines
                                        Text(
                                          'عالم الذهب؟',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            // Swissra-Bold, but fallback to default bold system Arabic font
                                            fontFamily: null,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 18.h,
                                            height: 30 / 20,
                                            letterSpacing: 0,
                                            color: AyarTheme.gold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                  
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w, // Responsive padding
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _LanguageOption(
                                          label: 'English',
                                          asset: 'assets/icons/flag_uk.png',
                                          fallback: const _UkFlag(),
                                          selected: _selected == AppLang.en,
                                          onTap:
                                              () => setState(
                                                () => _selected = AppLang.en,
                                              ),
                                        ),
                                        const SizedBox(width: 50),
                                        _LanguageOption(
                                          label: 'العربي',
                                          asset: 'assets/icons/flag_kuwait.png',
                                          fallback: const _KuwaitFlag(),
                                          selected: _selected == AppLang.ar,
                                          onTap:
                                              () => setState(
                                                () => _selected = AppLang.ar,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                  
                            SizedBox(height: bottomSpacing),
                            AyarButton(
                              label: 'Next',
                              variant: AyarButtonVariant.outline,
                              onPressed: _goNext,
                              textStyle: TextStyle(
                                fontFamily:
                                    AyarTheme.primaryFontFamily, // Sakkal Majalla
                                fontWeight: FontWeight.w700,
                                fontSize:
                                    24.h, // Increased from 24 to 26.sp for better visibility
                                height: 1.0, // 100% line-height
                                letterSpacing: 0,
                              ),
                            ),
                            SizedBox(height: 8.h), // Responsive spacing
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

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

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.asset,
    required this.fallback,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String asset;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? AyarTheme.gold : AyarTheme.gold.withOpacity(0.6);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 108.w, // Responsive width
            height: 108.h, // Responsive height
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  selected
                      ? AyarTheme.gold
                      : AyarTheme.surface.withOpacity(0.3),
              border: Border.all(
                color: borderColor,
                width: selected ? 3.w : 3.w,
              ), // Responsive border width
              boxShadow:
                  selected
                      ? [
                        BoxShadow(
                          color: AyarTheme.gold.withOpacity(0.25),
                          blurRadius: 16.r, // Responsive blur radius
                          spreadRadius: 1.w, // Responsive spread radius
                        ),
                      ]
                      : [],
            ),
            child: Center(child: _FlagImage(asset: asset, fallback: fallback)),
          ),
          SizedBox(height: 12.h), // Responsive spacing
          Text(
            label,
            textAlign: TextAlign.center,

            style: TextStyle(
              fontFamily:
                  AyarTheme
                      .primaryFontFamily, // System font for Arabic (Swissra-Bold fallback)
              fontWeight: FontWeight.w700,
              fontSize: 24.h, // Increased font sizes for better visibility
              height: 1.0, // 100% line-height
              letterSpacing: 0,
              color: AyarTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagImage extends StatelessWidget {
  const _FlagImage({required this.asset, required this.fallback});

  final String asset;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72.w, // Responsive width
      height: 48.h, // Responsive height
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}

class _AyarLogo extends StatelessWidget {
  const _AyarLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Image.asset(
        'assets/icons/ayar-24_Logo_1.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Text(
            'Ayar',
            style: AyarTheme.display.copyWith(
              color: AyarTheme.gold,
              fontSize: 34,
            ),
          );
        },
      ),
    );
  }
}

class _UkFlag extends StatelessWidget {
  const _UkFlag();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _UkFlagPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _UkFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()..color = const Color(0xFF00247D);
    canvas.drawRect(Offset.zero & size, blue);

    final white =
        Paint()
          ..color = Colors.white
          ..strokeWidth = size.height * 0.2
          ..strokeCap = StrokeCap.square;
    final red =
        Paint()
          ..color = const Color(0xFFCF142B)
          ..strokeWidth = size.height * 0.1
          ..strokeCap = StrokeCap.square;

    // Horizontal & vertical crosses
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.2),
      white,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.4, 0, size.width * 0.2, size.height),
      white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.1),
      red,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.45, 0, size.width * 0.1, size.height),
      red,
    );

    final whiteDiagonal =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.15;
    final redDiagonal =
        Paint()
          ..color = const Color(0xFFCF142B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.07;

    canvas.drawLine(
      Offset.zero,
      Offset(size.width, size.height),
      whiteDiagonal,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height),
      whiteDiagonal,
    );
    canvas.drawLine(
      Offset(size.width * 0.05, 0),
      Offset(size.width, size.height * 0.95),
      redDiagonal,
    );
    canvas.drawLine(
      Offset(size.width * 0.95, 0),
      Offset(0, size.height * 0.95),
      redDiagonal,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KuwaitFlag extends StatelessWidget {
  const _KuwaitFlag();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _KuwaitFlagPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _KuwaitFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final stripeHeight = size.height / 3;

    paint.color = const Color(0xFF009E49);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, stripeHeight), paint);

    paint.color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight, size.width, stripeHeight),
      paint,
    );

    paint.color = const Color(0xFFD21034);
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight * 2, size.width, stripeHeight),
      paint,
    );

    paint.color = Colors.black;
    final path =
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width * 0.35, stripeHeight)
          ..lineTo(size.width * 0.35, stripeHeight * 2)
          ..lineTo(0, size.height)
          ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
