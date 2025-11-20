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
              final panelWidth = (constraints.maxWidth * 0.88).clamp(
                320.0,
                520.0,
              );
              final panelHeight = (constraints.maxHeight * 0.86).clamp(
                540.0,
                780.0,
              );
              return Center(
                child: Container(
                  width: panelWidth,
                  height: panelHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 32,
                  ),
                  decoration: AyarTheme.panelDecoration(borderRadius: 60),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: _OnboardingIllustration(
                                asset:
                                    'assets/images/onboarding/onboarding_kuwait.png',
                                overlay: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AyarTheme.charcoal.withOpacity(0.25),
                                    AyarTheme.charcoal.withOpacity(0.5),
                                  ],
                                  stops: const [0, 0.55, 1],
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'DISCOVER KUWAIT’S FIRST PLATFORM',
                              textAlign: TextAlign.center,
                              style: AyarTheme.title.copyWith(
                                letterSpacing: 1.4,
                                fontSize: 18,
                                color: AyarTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 340),
                              child: Text(
                                'where you can buy stunning jewellery, invest in pure gold and manage it all in one place.',
                                textAlign: TextAlign.center,
                                style: AyarTheme.body.copyWith(
                                  color: AyarTheme.textPrimary.withOpacity(0.9),
                                  fontSize: 14.5,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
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
