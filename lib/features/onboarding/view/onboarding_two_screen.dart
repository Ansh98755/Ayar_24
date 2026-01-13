import 'dart:async';
import 'dart:math' as math;
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingTwoScreen extends ConsumerWidget {
  const OnboardingTwoScreen({super.key, required this.router});

  final AppRouter router;

  Future<void> _openLoginSheet(BuildContext context, WidgetRef ref) async {
    await ref
        .read(appSessionControllerProvider.notifier)
        .markOnboardingComplete();
    final currentPhone = '';
    final result = await router.openLoginSheet(
      context: context,
      initialPhone: currentPhone.isEmpty ? null : currentPhone,
      onSkip: () => _handleSkip(context, ref),
    );
    if (result == null || !context.mounted) return;
    if (!result.kycRequired) {
      _goToMain(context);
      return;
    }
    Navigator.of(context).pushNamed(
      AppRouter.kyc,
      arguments: KycArguments(phoneNumber: result.phoneNumber),
    );
  }

  Future<void> _handleSkip(BuildContext context, WidgetRef ref) async {
    await ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    _goToMain(context);
  }

  void _goToMain(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  print('[OnboardingTwoScreen] Rendering background image');
                  print(
                    '[OnboardingTwoScreen] Screen size: ${screenWidth}x${screenHeight}, SafeArea top: $safeAreaTop',
                  );
                }

                return Stack(
                  children: [
                    SizedBox(
                      width: screenWidth,
                      height: screenHeight - safeAreaTop,
                      child: Image.asset(
                        'assets/onboarding_screen_background.png',
                        fit: BoxFit.cover,
                        width: screenWidth,
                        height: screenHeight - safeAreaTop,
                        frameBuilder: (
                          context,
                          child,
                          frame,
                          wasSynchronouslyLoaded,
                        ) {
                          if (kDebugMode) {
                            if (wasSynchronouslyLoaded) {
                              print(
                                '[OnboardingTwoScreen] Image loaded synchronously',
                              );
                            } else if (frame != null) {
                              print(
                                '[OnboardingTwoScreen] Image frame loaded successfully',
                              );
                            } else {
                              print(
                                '[OnboardingTwoScreen] Image frame is null (still loading)',
                              );
                            }
                          }
                          if (frame == null && !wasSynchronouslyLoaded) {
                            return Container(
                              color: AyarTheme.charcoal.withOpacity(0.5),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AyarTheme.gold,
                                ),
                              ),
                            );
                          }
                          return child;
                        },
                        errorBuilder: (context, error, stackTrace) {
                          if (kDebugMode) {
                            print(
                              '[OnboardingTwoScreen] ERROR loading image: $error',
                            );
                          }
                          return Container(color: AyarTheme.charcoal);
                        },
                      ),
                    ),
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
          // Content above background - with gold border around content area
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

                return Center(
                  child: Container(
                    width: width,
                    height: height,
                    padding: EdgeInsets.symmetric(
                      horizontal: 22.w, // Responsive padding
                      vertical: 28.h, // Responsive padding
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(borderRadius),
                      border: Border.all(
                        color: AyarTheme.gold.withOpacity(0.55),
                        width: 1.4,
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, innerConstraints) {
                        final heightScale = innerConstraints.maxHeight / 640.0;
                        final widthScale = innerConstraints.maxWidth / 360.0;
                        final scale = math
                            .min(1.0, math.min(heightScale, widthScale))
                            .clamp(0.72, 1.0);
                        final titleFontSize =
                            (20 * scale).clamp(16.0, 20.0).toDouble();
                        final bodyFontSize =
                            (20 * scale).clamp(15.0, 20.0).toDouble();
                        final titleLetterSpacing = titleFontSize * 0.04;
                        final bodyLetterSpacing = bodyFontSize * 0.04;
                        final topSpacing =
                            (8 * scale).clamp(4.0, 8.0).toDouble();
                        final sectionSpacing =
                            (24 * scale).clamp(12.0, 24.0).toDouble();
                        final headerSpacing =
                            (12 * scale).clamp(6.0, 12.0).toDouble();
                        final itemSpacing =
                            (8 * scale).clamp(4.0, 8.0).toDouble();
                        final buttonSpacing =
                            (32 * scale).clamp(16.0, 40.0).toDouble();
                        final bottomSpacing =
                            (8 * scale).clamp(6.0, 8.0).toDouble();
                        final numberWidth =
                            (28 * scale).clamp(22.0, 28.0).toDouble();
                        final availableTopHeight = math.max(
                          0.0,
                          innerConstraints.maxHeight -
                              topSpacing -
                              buttonSpacing -
                              56.0 -
                              bottomSpacing,
                        );
                        final gifHeight = math.min(
                          400.0,
                          availableTopHeight * 0.6,
                        );
                        final titleStyle = TextStyle(
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontWeight: FontWeight.w700,
                          fontSize: titleFontSize,
                          // 4% letter-spacing of font size
                          letterSpacing: titleLetterSpacing,
                          // 100% line-height
                          height: 1.0,
                          color: AyarTheme.textPrimary,
                        );

                        return Column(
                          children: [
                            SizedBox(height: topSpacing),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: gifHeight,
                                    width: double.infinity,
                                    child: _OnboardingGifCarousel(
                                      height: gifHeight,
                                    ),
                                  ),
                                  SizedBox(height: sectionSpacing),
                                  Text(
                                    'WHAT MAKES US DIFFERENT?',
                                    textAlign: TextAlign.center,
                                    style: titleStyle,
                                  ),
                                  SizedBox(height: headerSpacing),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 420,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        _NumberedText(
                                          index: 1,
                                          text:
                                              'Real time gold prices every 15 seconds,',
                                          fontSize: bodyFontSize,
                                          letterSpacing: bodyLetterSpacing,
                                          numberWidth: numberWidth,
                                        ),
                                        SizedBox(height: itemSpacing),
                                        _NumberedText(
                                          index: 2,
                                          text:
                                              'Easy & Instant Gold & Silver Trading,',
                                          fontSize: bodyFontSize,
                                          letterSpacing: bodyLetterSpacing,
                                          numberWidth: numberWidth,
                                        ),
                                        SizedBox(height: itemSpacing),
                                        _NumberedText(
                                          index: 3,
                                          text:
                                              'GoldGPT, your personal gold advisor.',
                                          fontSize: bodyFontSize,
                                          letterSpacing: bodyLetterSpacing,
                                          numberWidth: numberWidth,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: buttonSpacing),
                            AyarButton(
                              label: 'Next',
                              variant: AyarButtonVariant.outline,
                              onPressed: () => _openLoginSheet(context, ref),
                            ),
                            SizedBox(height: bottomSpacing),
                          ],
                        );
                      },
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

class _NumberedText extends StatelessWidget {
  const _NumberedText({
    required this.index,
    required this.text,
    required this.fontSize,
    required this.letterSpacing,
    required this.numberWidth,
  });

  final int index;
  final String text;
  final double fontSize;
  final double letterSpacing;
  final double numberWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Number with fixed width for symmetric alignment
        SizedBox(
          width: numberWidth,
          child: Text(
            '$index.',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: fontSize,
              // 4% letter-spacing of font size
              letterSpacing: letterSpacing,
              // 100% line-height
              height: 1.0,
              color: AyarTheme.gold,
            ),
          ),
        ),
        SizedBox(width: 10.w), // Responsive spacing
        // Text content with flexible width
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontWeight: FontWeight.w400,
              fontSize: fontSize,
              // 4% letter-spacing of font size
              letterSpacing: letterSpacing,
              // 100% line-height
              height: 1.0,
              color: AyarTheme.textPrimary.withOpacity(0.92),
            ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingGifCarousel extends StatefulWidget {
  const _OnboardingGifCarousel({required this.height});

  final double height;

  @override
  State<_OnboardingGifCarousel> createState() => _OnboardingGifCarouselState();
}

class _OnboardingGifCarouselState extends State<_OnboardingGifCarousel> {
  late final PageController _pageController;
  late final List<String> _gifAssets;
  Timer? _timer;
  int _currentIndex = 0;

  static const _slideDuration = Duration(milliseconds: 600);
  static const _displayDuration = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _gifAssets = const [
      'assets/gif/first.gif',
      'assets/gif/second.gif',
      'assets/gif/third.gif',
    ];
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    _timer = Timer.periodic(_displayDuration, (timer) {
      if (!mounted || _gifAssets.isEmpty) return;
      final next = (_currentIndex + 1) % _gifAssets.length;
      setState(() {
        _currentIndex = next;
      });
      _pageController.animateToPage(
        next,
        duration: _slideDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: PageView.builder(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _gifAssets.length,
          itemBuilder: (context, index) {
            final asset = _gifAssets[index];
            return Image.asset(
              asset,
              fit: BoxFit.contain,
              alignment: Alignment.center,
            );
          },
        ),
      ),
    );
  }
}
