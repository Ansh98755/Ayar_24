import 'dart:math' as math;

import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/star_pattern_background.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingTwoScreen extends ConsumerWidget {
  const OnboardingTwoScreen({super.key, required this.router});

  final AppRouter router;

  Future<void> _openLoginSheet(BuildContext context, WidgetRef ref) async {
    await ref
        .read(appSessionControllerProvider.notifier)
        .markOnboardingComplete();
    final currentPhone = ref.read(authFlowControllerProvider).phoneNumber;
    final phone = await router.openLoginSheet(
      context: context,
      initialPhone: currentPhone.isEmpty ? null : currentPhone,
      onSkip: () => _handleSkip(context, ref),
    );
    if (phone == null || !context.mounted) return;
    ref
        .read(authFlowControllerProvider.notifier)
        .initializeOtpFlow(phoneNumber: phone, inlineBoxes: true);
    Navigator.of(context).pushNamed(
      AppRouter.otp,
      arguments: OtpArguments(phoneNumber: phone, inlineBoxes: true),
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
      backgroundColor: AyarTheme.charcoal,
      body: StarPatternBackground(
        gradientColors: const [Color(0xFF302F2F), Color(0xFF191817)],
        patternColor: AyarTheme.gold.withOpacity(0.08),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth * 0.88).clamp(320.0, 520.0);
              final height = (constraints.maxHeight * 0.84).clamp(520.0, 760.0);
              return Center(
                child: Container(
                  width: width,
                  height: height,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 36,
                  ),
                  decoration: AyarTheme.panelDecoration(
                    borderRadius: 60,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF2A2727).withOpacity(0.82),
                        const Color(0xFF151211).withOpacity(0.94),
                      ],
                    ),
                  ).copyWith(
                    border: Border.all(color: AyarTheme.gold.withOpacity(0.55)),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, innerConstraints) {
                            final minHeight = math.max(
                              innerConstraints.maxHeight - 64,
                              0.0,
                            );
                            return SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: minHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 12),
                                    const _RocketArtwork(),
                                    const SizedBox(height: 32),
                                    Text(
                                      'WHAT MAKES US DIFFERENT?',
                                      textAlign: TextAlign.center,
                                      style: AyarTheme.title.copyWith(
                                        letterSpacing: 1.4,
                                        fontSize: 18,
                                        color: AyarTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 320,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: const [
                                          _NumberedText(
                                            index: 1,
                                            text:
                                                'Real time gold prices every 15 seconds,',
                                          ),
                                          SizedBox(height: 12),
                                          _NumberedText(
                                            index: 2,
                                            text:
                                                'Easy & Instant Gold & Silver Trading,',
                                          ),
                                          SizedBox(height: 12),
                                          _NumberedText(
                                            index: 3,
                                            text:
                                                'GoldGPT, your personal gold advisor.',
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      AyarButton(
                        label: 'Next',
                        variant: AyarButtonVariant.outline,
                        onPressed: () => _openLoginSheet(context, ref),
                      ),
                      const SizedBox(height: 8),
                    ],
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

class _NumberedText extends StatelessWidget {
  const _NumberedText({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$index.',
          style: AyarTheme.body.copyWith(
            color: AyarTheme.gold,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AyarTheme.body.copyWith(
              color: AyarTheme.textPrimary.withOpacity(0.9),
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _RocketArtwork extends StatelessWidget {
  const _RocketArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Image.asset(
            'assets/images/onboarding/onboarding_rocket.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
              return const Icon(
                Icons.rocket_launch_outlined,
                size: 96,
                color: AyarTheme.gold,
              );
            },
          ),
        ),
      ),
    );
  }
}
