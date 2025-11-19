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
      body: StarPatternBackground(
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
                  ).copyWith(
                    border: Border.all(color: AyarTheme.gold.withOpacity(0.4)),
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
                                    SizedBox(
                                      height: 200,
                                      child: CustomPaint(
                                        painter: _RocketPainter(),
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                    Text(
                                      'WHAT MAKES US DIFFERENT?',
                                      textAlign: TextAlign.center,
                                      style: AyarTheme.title.copyWith(
                                        letterSpacing: 1.2,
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
                                                'Real-time gold prices every 15 seconds',
                                          ),
                                          SizedBox(height: 12),
                                          _NumberedText(
                                            index: 2,
                                            text:
                                                'Easy & Instant Gold & Silver Trading',
                                          ),
                                          SizedBox(height: 12),
                                          _NumberedText(
                                            index: 3,
                                            text:
                                                'GoldGPT, your personal gold advisor',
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
                        onPressed: () => _openLoginSheet(context, ref),
                      ),
                      const SizedBox(height: 12),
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
        Text('$index.', style: AyarTheme.body.copyWith(color: AyarTheme.gold)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: AyarTheme.body)),
      ],
    );
  }
}

class _RocketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bodyRadius = size.width * 0.25;
    final center = Offset(size.width / 2, size.height * 0.45);
    final bodyPaint = Paint()..color = AyarTheme.surface;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: bodyRadius * 1.4,
          height: size.height * 0.55,
        ),
        const Radius.circular(32),
      ),
      bodyPaint,
    );

    final nosePaint = Paint()..color = const Color(0xFF009E49);
    final nosePath =
        Path()
          ..moveTo(center.dx, size.height * 0.05)
          ..lineTo(center.dx - bodyRadius * 0.8, size.height * 0.3)
          ..lineTo(center.dx + bodyRadius * 0.8, size.height * 0.3)
          ..close();
    canvas.drawPath(nosePath, nosePaint);

    final flagRect = Rect.fromCenter(
      center: center,
      width: bodyRadius * 1.2,
      height: size.height * 0.2,
    );
    final flagPaint = Paint()..color = const Color(0xFFD21034);
    canvas.drawRect(flagRect, flagPaint);
    canvas.drawRect(
      flagRect.deflate(flagRect.height / 3),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        flagRect.left,
        flagRect.top,
        flagRect.width,
        flagRect.height / 3,
      ),
      Paint()..color = const Color(0xFF009E49),
    );
    final blackWing =
        Path()
          ..moveTo(flagRect.left - 20, flagRect.bottom)
          ..quadraticBezierTo(
            flagRect.left - 60,
            flagRect.bottom + 40,
            flagRect.left - 20,
            flagRect.bottom + 80,
          )
          ..lineTo(flagRect.left + 10, flagRect.bottom + 20)
          ..close();
    canvas.drawPath(blackWing, Paint()..color = Colors.black);
    canvas.drawPath(
      blackWing.shift(Offset(flagRect.width + 20, 0)),
      Paint()..color = Colors.black,
    );

    final basePaint = Paint()..color = AyarTheme.goldDim;
    final baseRect = Rect.fromCenter(
      center: Offset(center.dx, size.height * 0.78),
      width: bodyRadius,
      height: size.height * 0.18,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        baseRect,
        bottomLeft: const Radius.circular(18),
        bottomRight: const Radius.circular(18),
      ),
      basePaint,
    );

    final flamePaint = Paint()..color = AyarTheme.warning;
    final flamePath =
        Path()
          ..moveTo(center.dx, size.height)
          ..quadraticBezierTo(
            center.dx - 20,
            size.height - 40,
            center.dx,
            size.height - 90,
          )
          ..quadraticBezierTo(
            center.dx + 20,
            size.height - 40,
            center.dx,
            size.height,
          )
          ..close();
    canvas.drawPath(flamePath, flamePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
