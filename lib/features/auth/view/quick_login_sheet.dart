import 'dart:math' as math;

import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuickLoginSheet extends ConsumerStatefulWidget {
  const QuickLoginSheet({super.key, this.initialPhone, this.onSkip});

  final String? initialPhone;
  final VoidCallback? onSkip;

  @override
  ConsumerState<QuickLoginSheet> createState() => _QuickLoginSheetState();
}

class _QuickLoginSheetState extends ConsumerState<QuickLoginSheet> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final initialPhone =
        widget.initialPhone ?? ref.read(authFlowControllerProvider).phoneNumber;
    _phoneController = TextEditingController(text: initialPhone);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(authFlowControllerProvider.notifier).updatePhone(initialPhone);
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _verify() {
    final notifier = ref.read(authFlowControllerProvider.notifier);
    notifier.updatePhone(_phoneController.text);
    if (!notifier.validatePhone()) return;
    Navigator.of(context).pop(_phoneController.text);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authFlowControllerProvider);
    final notifier = ref.read(authFlowControllerProvider.notifier);
    final media = MediaQuery.of(context);
    final height = media.size.height * 0.7;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          color: AyarTheme.charcoal,
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AyarTheme.textSecondary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'QUICK LOGIN',
              style: AyarTheme.title.copyWith(color: AyarTheme.gold),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: height * 0.25,
              child: CustomPaint(
                painter: _LockPainter(),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Please enter your phone number to continue.',
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'We will share you a confirmation code.',
              style: AyarTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AyarTextField(
              controller: _phoneController,
              hintText: 'Phone No.',
              prefix: const FlagPrefix(),
              isPhone: true,
              maxLength: 8,
              onChanged: (value) {
                notifier
                  ..updatePhone(value)
                  ..clearError();
              },
              errorText: authState.errorMessage,
            ),
            const Spacer(),
            AyarButton(
              label: 'Verify',
              onPressed: authState.isPhoneValid ? _verify : null,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(appSessionControllerProvider.notifier).markLoggedIn();
                widget.onSkip?.call();
              },
              child: Text(
                'SKIP',
                style: AyarTheme.body.copyWith(
                  color: AyarTheme.gold,
                  letterSpacing: 2,
                ),
              ),
            ),
            SizedBox(height: media.padding.bottom),
          ],
        ),
      ),
    );
  }
}

class _LockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lockBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.2,
        size.height * 0.4,
        size.width * 0.6,
        size.height * 0.45,
      ),
      const Radius.circular(22),
    );
    final bodyPaint =
        Paint()
          ..shader = LinearGradient(
            colors: [AyarTheme.gold, AyarTheme.goldDim],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(lockBody.outerRect);
    canvas.drawRRect(lockBody, bodyPaint);

    final shacklePaint =
        Paint()
          ..color = Colors.white.withOpacity(0.9)
          ..strokeWidth = size.width * 0.08
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    final shackleRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.35),
      width: size.width * 0.4,
      height: size.height * 0.5,
    );
    canvas.drawArc(shackleRect, math.pi, math.pi, false, shacklePaint);

    final keyholePaint = Paint()..color = AyarTheme.surface;
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.62),
      12,
      keyholePaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.7),
        width: 8,
        height: 26,
      ),
      keyholePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
