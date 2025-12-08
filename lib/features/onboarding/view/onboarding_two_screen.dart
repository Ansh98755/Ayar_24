import 'dart:math' as math;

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
    final currentPhone = '';
    final result = await router.openLoginSheet(
      context: context,
      initialPhone: currentPhone.isEmpty ? null : currentPhone,
      onSkip: () => _handleSkip(context, ref),
    );
    if (result == null || !context.mounted) return;
    if (!result.kycRequired) return;
    Navigator.of(
      context,
    ).pushNamed(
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
      backgroundColor: AyarTheme.charcoal,
      body: StarPatternBackground(
        gradientColors: const [Color(0xFF302F2F), Color(0xFF191817)],
        patternColor: AyarTheme.gold.withOpacity(0.08),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minWidth = math.min(340.0, constraints.maxWidth);
              final maxWidth = math.min(560.0, constraints.maxWidth);
              final width = (constraints.maxWidth * 0.96)
                  .clamp(minWidth, maxWidth)
                  .toDouble();
              final minHeight = math.min(560.0, constraints.maxHeight);
              final maxHeight = math.min(860.0, constraints.maxHeight);
              final height = (constraints.maxHeight * 0.94)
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
                                    const SizedBox(height: 8),
                                    const _RocketArtwork(),
                                    const SizedBox(height: 24),
                                    Text(
                                      'WHAT MAKES US DIFFERENT?',
                                      textAlign: TextAlign.center,
                                      style: AyarTheme.title.copyWith(
                                        letterSpacing: 0.8,
                                        fontSize: 20,
                                        color: AyarTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 360,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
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
                                    const SizedBox(height: 24),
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
          style: AyarTheme.title.copyWith(
            color: AyarTheme.gold,
            fontSize: 20,
            letterSpacing: 0.8,
            height: 1.05,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AyarTheme.body.copyWith(
              color: AyarTheme.textPrimary.withOpacity(0.92),
              fontSize: 20,
              height: 1.05,
              letterSpacing: 0.8,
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
      height: 300,
      width: double.infinity,
      child: Image.asset(
        'assets/images/onboarding_illustrations2.png',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, __, ___) {
          return const Icon(
            Icons.rocket_launch_outlined,
            size: 96,
            color: AyarTheme.gold,
          );
        },
      ),
    );
  }
}
