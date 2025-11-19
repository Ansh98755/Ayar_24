import 'dart:math' as math;

import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/widgets/star_pattern_background.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final initialEmail = ref.read(kycControllerProvider).email;
    _emailController = TextEditingController(text: initialEmail)
      ..addListener(_onEmailChanged);
    _phoneController = TextEditingController(
      text: '+965 ${widget.phoneNumber}',
    );
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_onEmailChanged)
      ..dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onEmailChanged() {
    ref.read(kycControllerProvider.notifier).updateEmail(_emailController.text);
  }

  Future<void> _sendEmailOtp() async {
    final state = ref.read(kycControllerProvider);
    if (!state.isValidEmail) {
      _showToast('Enter a valid email first');
      return;
    }
    final success = await ref.read(kycControllerProvider.notifier).sendOtp();
    if (!mounted || !success) return;
    _showToast('Email OTP sent');
  }

  void _verifyEmail(KycState state) {
    if (!state.isValidEmail) {
      _shakeInvalid();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('KYC Verified!'),
        backgroundColor: AyarTheme.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
    ref.read(kycControllerProvider.notifier).reset();
    ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    Navigator.of(context).pushReplacementNamed(AppRouter.main);
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AyarTheme.surface,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _shakeInvalid() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Please enter a valid email to proceed.'),
        backgroundColor: AyarTheme.warning,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kycState = ref.watch(kycControllerProvider);
    return Scaffold(
      body: StarPatternBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;
              final minHeight = math.max(
                constraints.maxHeight - bottomInset,
                0.0,
              );
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 24),
                      const _ProgressBadge(),
                      const SizedBox(height: 32),
                      AyarTextField(
                        controller: _phoneController,
                        enabled: false,
                        prefix: const FlagPrefix(),
                        suffix: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AyarTheme.success.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '✔',
                            style: AyarTheme.body.copyWith(
                              color: AyarTheme.success,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      AyarTextField(
                        controller: _emailController,
                        hintText: 'Enter Email',
                        keyboardType: TextInputType.emailAddress,
                        suffix: TextButton(
                          onPressed: kycState.sending ? null : _sendEmailOtp,
                          child:
                              kycState.sending
                                  ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Text(
                                    'Send OTP',
                                    style: AyarTheme.body.copyWith(
                                      color: AyarTheme.gold,
                                    ),
                                  ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      AyarButton(
                        label: 'Verify',
                        onPressed:
                            kycState.isValidEmail
                                ? () => _verifyEmail(kycState)
                                : null,
                      ),
                      const SizedBox(height: 32),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'SKIP',
                            style: AyarTheme.body.copyWith(
                              color: AyarTheme.gold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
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

class _ProgressBadge extends StatelessWidget {
  const _ProgressBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(size: const Size.square(160), painter: _RingPainter()),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'OTP',
                style: AyarTheme.body.copyWith(
                  color: AyarTheme.gold,
                  letterSpacing: 1.8,
                ),
              ),
              Text('VERIFIED', style: AyarTheme.title.copyWith(fontSize: 18)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final base =
        Paint()
          ..color = AyarTheme.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12;
    final rect = Offset.zero & size;
    canvas.drawArc(rect.deflate(12), 0, 2 * math.pi, false, base);

    final progress =
        Paint()
          ..shader = const LinearGradient(
            colors: [AyarTheme.gold, AyarTheme.goldDim],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(12), -math.pi / 2, 2.8, false, progress);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
