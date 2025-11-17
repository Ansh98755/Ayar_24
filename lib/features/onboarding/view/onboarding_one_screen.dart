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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = (constraints.maxWidth * 0.88).clamp(320.0, 520.0);
            final panelHeight = (constraints.maxHeight * 0.84).clamp(540.0, 760.0);
            return Center(
              child: Container(
                width: panelWidth,
                height: panelHeight,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 32),
                decoration: AyarTheme.panelDecoration(borderRadius: 60),
                child: Column(
                  children: [
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        color: AyarTheme.gold.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: CustomPaint(
                              painter: _SkylinePainter(),
                              child: const SizedBox.expand(),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'DISCOVER KUWAIT’S FIRST PLATFORM',
                            textAlign: TextAlign.center,
                            style: AyarTheme.title.copyWith(letterSpacing: 1.2),
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Text(
                              'where you can buy stunning jewellery, invest in pure gold and manage it all in one place.',
                              textAlign: TextAlign.center,
                              style: AyarTheme.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AyarButton(
                      label: 'Next',
                      onPressed: () => _next(context),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      colors: [
        AyarTheme.goldDim.withOpacity(0.05),
        AyarTheme.goldDim,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    final paint = Paint()..shader = gradient.createShader(Offset.zero & size);
    final baseHeight = size.height * 0.55;
    final skyline = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, baseHeight)
      ..lineTo(size.width * 0.1, baseHeight - 30)
      ..lineTo(size.width * 0.12, baseHeight - 80)
      ..lineTo(size.width * 0.18, baseHeight - 80)
      ..lineTo(size.width * 0.18, baseHeight)
      ..lineTo(size.width * 0.25, baseHeight - 50)
      ..lineTo(size.width * 0.25, baseHeight - 130)
      ..lineTo(size.width * 0.28, baseHeight - 130)
      ..lineTo(size.width * 0.28, baseHeight - 20)
      ..lineTo(size.width * 0.35, baseHeight - 60)
      ..lineTo(size.width * 0.35, baseHeight - 140)
      ..lineTo(size.width * 0.38, baseHeight - 140)
      ..lineTo(size.width * 0.38, baseHeight - 20)
      ..lineTo(size.width * 0.42, baseHeight - 20)
      ..lineTo(size.width * 0.42, baseHeight - 90)
      ..lineTo(size.width * 0.47, baseHeight - 90)
      ..lineTo(size.width * 0.47, baseHeight - 210)
      ..lineTo(size.width * 0.5, baseHeight - 220)
      ..lineTo(size.width * 0.53, baseHeight - 200)
      ..lineTo(size.width * 0.53, baseHeight - 60)
      ..lineTo(size.width * 0.6, baseHeight - 60)
      ..lineTo(size.width * 0.6, baseHeight - 20)
      ..lineTo(size.width * 0.68, baseHeight - 80)
      ..lineTo(size.width * 0.68, baseHeight - 140)
      ..lineTo(size.width * 0.75, baseHeight - 140)
      ..lineTo(size.width * 0.75, baseHeight)
      ..lineTo(size.width * 0.82, baseHeight - 40)
      ..lineTo(size.width * 0.82, baseHeight - 110)
      ..lineTo(size.width * 0.86, baseHeight - 110)
      ..lineTo(size.width * 0.86, baseHeight - 30)
      ..lineTo(size.width * 0.92, baseHeight - 60)
      ..lineTo(size.width * 0.92, baseHeight)
      ..lineTo(size.width, baseHeight - 30)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(skyline, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
