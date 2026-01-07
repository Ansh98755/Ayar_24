import 'dart:async';
import 'dart:math' as math;

import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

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
    if (!result.kycRequired) return;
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
                    // Semi-transparent overlay to improve readability
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AyarTheme.charcoal.withOpacity(0.3),
                              AyarTheme.charcoal.withOpacity(0.5),
                              AyarTheme.charcoal.withOpacity(0.7),
                            ],
                            stops: const [0.0, 0.5, 1.0],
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(borderRadius),
                      border: Border.all(
                        color: AyarTheme.gold.withOpacity(0.55),
                        width: 1.4,
                      ),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),
                          const _OnboardingGifCarousel(),
                          const SizedBox(height: 24),
                          Text(
                            'WHAT MAKES US DIFFERENT?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                              // 4% letter-spacing of 20px = 0.8px
                              letterSpacing: 20 * 0.04,
                              // 100% line-height
                              height: 1.0,
                              color: AyarTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: const [
                                _NumberedText(
                                  index: 1,
                                  text:
                                      'Real time gold prices every 15 seconds,',
                                ),
                                SizedBox(height: 8),
                                _NumberedText(
                                  index: 2,
                                  text: 'Easy & Instant Gold & Silver Trading,',
                                ),
                                SizedBox(height: 8),
                                _NumberedText(
                                  index: 3,
                                  text: 'GoldGPT, your personal gold advisor.',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          AyarButton(
                            label: 'Next',
                            variant: AyarButtonVariant.outline,
                            onPressed: () => _openLoginSheet(context, ref),
                          ),
                          const SizedBox(height: 8),
                        ],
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

class _NumberedText extends StatelessWidget {
  const _NumberedText({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Number with fixed width for symmetric alignment
        SizedBox(
          width: 28,
          child: Text(
            '$index.',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              // 4% letter-spacing of 20px = 0.8px
              letterSpacing: 20 * 0.04,
              // 100% line-height
              height: 1.0,
              color: AyarTheme.gold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Text content with flexible width
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontWeight: FontWeight.w400,
              fontSize: 20,
              // 4% letter-spacing of 20px = 0.8px
              letterSpacing: 20 * 0.04,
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
  const _OnboardingGifCarousel();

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
      height: 400,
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
