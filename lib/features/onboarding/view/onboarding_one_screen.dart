import 'dart:math' as math;

import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class OnboardingOneScreen extends StatelessWidget {
  const OnboardingOneScreen({super.key});

  void _next(BuildContext context) {
    Navigator.of(context).pushNamed(AppRouter.onboardingTwo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF302E2E), Color(0xFF201E1E)],
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minWidth = math.min(340.0, constraints.maxWidth);
              final maxWidth = math.min(560.0, constraints.maxWidth);
              final panelWidth =
                  (constraints.maxWidth * 0.96)
                      .clamp(minWidth, maxWidth)
                      .toDouble();
              final minHeight = math.min(560.0, constraints.maxHeight);
              final maxHeight = math.min(860.0, constraints.maxHeight);
              final panelHeight =
                  (constraints.maxHeight * 0.94)
                      .clamp(minHeight, maxHeight)
                      .toDouble();
              final borderRadius =
                  (panelWidth * 0.12).clamp(36.0, 60.0).toDouble();
              return Center(
                child: Container(
                  width: panelWidth,
                  height: panelHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 24,
                  ),
                  decoration: AyarTheme.panelDecoration(
                    borderRadius: borderRadius,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: _OnboardingIllustration(
                                asset: 'assets/images/onboarding_1_illustrations.png',
                                overlay: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AyarTheme.charcoal.withOpacity(0.18),
                                    AyarTheme.charcoal.withOpacity(0.42),
                                  ],
                                  stops: const [0, 0.55, 1],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'DISCOVER KUWAIT’S FIRST PLATFORM',
                              textAlign: TextAlign.center,
                              style: AyarTheme.title.copyWith(
                                letterSpacing: 0.8,
                                fontSize: 20,
                                color: AyarTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 360),
                              child: Text(
                                'where you can buy stunning jewellery, invest in pure gold and manage it all in one place.',
                                textAlign: TextAlign.center,
                                style: AyarTheme.body.copyWith(
                                  color: AyarTheme.textPrimary.withOpacity(0.9),
                                  fontSize: 20,
                                  height: 1.05,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      AyarButton(
                        label: 'Next',
                        variant: AyarButtonVariant.outline,
                        onPressed: () => _next(context),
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

class _OnboardingIllustration extends StatelessWidget {
  const _OnboardingIllustration({required this.asset, this.overlay});

  final String asset;
  final Gradient? overlay;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(48),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2E2B2B), Color(0xFF0F0D0D)],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) {
                return const Icon(
                  Icons.image_not_supported_outlined,
                  size: 96,
                  color: AyarTheme.gold,
                );
              },
            ),
          ),
          if (overlay != null)
            Positioned.fill(
              child: DecoratedBox(decoration: BoxDecoration(gradient: overlay)),
            ),
        ],
      ),
    );
  }
}
