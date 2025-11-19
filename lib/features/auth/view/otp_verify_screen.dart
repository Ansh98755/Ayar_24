import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/widgets/otp_boxes.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({
    super.key,
    required this.phoneNumber,
    required this.router,
    this.inlineBoxes = true,
  });

  final String phoneNumber;
  final AppRouter router;
  final bool inlineBoxes;

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _fieldController;
  late final TextEditingController _displayPhoneController;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _fieldController = TextEditingController();
    _displayPhoneController = TextEditingController(
      text: '+965 ${widget.phoneNumber}',
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6, end: 0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeOut),
    );
    ref
        .read(authFlowControllerProvider.notifier)
        .initializeOtpFlow(
          phoneNumber: widget.phoneNumber,
          inlineBoxes: widget.inlineBoxes,
        );
    ref.listen<AuthFlowState>(authFlowControllerProvider, (previous, next) {
      if (previous?.phoneNumber != next.phoneNumber) {
        _displayPhoneController.text = '+965 ${next.phoneNumber}';
      }
    });
  }

  @override
  void dispose() {
    ref.read(authFlowControllerProvider.notifier).stopTimer();
    _fieldController.dispose();
    _displayPhoneController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _editPhone() async {
    final currentPhone = ref.read(authFlowControllerProvider).phoneNumber;
    final updated = await widget.router.openLoginSheet(
      context: context,
      initialPhone: currentPhone,
      onSkip: _goToMain,
    );
    if (updated == null || !mounted) return;
    ref
        .read(authFlowControllerProvider.notifier)
        .initializeOtpFlow(
          phoneNumber: updated,
          inlineBoxes: widget.inlineBoxes,
        );
    Navigator.of(context).pushReplacementNamed(
      AppRouter.otp,
      arguments: OtpArguments(
        phoneNumber: updated,
        inlineBoxes: widget.inlineBoxes,
      ),
    );
  }

  void _resend() {
    final state = ref.read(authFlowControllerProvider);
    if (!state.canResend) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('OTP resent'),
        backgroundColor: AyarTheme.surface,
      ),
    );
    ref.read(authFlowControllerProvider.notifier).startTimer();
  }

  void _onVerify(AuthFlowState state) {
    if (!state.isOtpComplete) {
      _shakeController.forward(from: 0);
      return;
    }
    Navigator.of(context).pushNamed(
      AppRouter.kyc,
      arguments: KycArguments(phoneNumber: state.phoneNumber),
    );
  }

  String _timerText(int secondsLeft) =>
      '00:${secondsLeft.toString().padLeft(2, '0')}';

  String _maskedPhone(String phone) {
    final digits = phone.padRight(8, '0');
    final first = digits.substring(0, 4);
    final last = digits.substring(digits.length - 2);
    return '+965 $first••$last';
  }

  void _goToMain() {
    if (!mounted) return;
    ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authFlowControllerProvider);
    final maskedPhone = _maskedPhone(authState.phoneNumber);
    final timerText = _timerText(authState.secondsLeft);
    final notifier = ref.read(authFlowControllerProvider.notifier);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        RichText(
          textAlign: TextAlign.center,
          text: context.l10n.translateSpan(
            TextSpan(
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
              children: [
                const TextSpan(text: 'We’ve shared an OTP via WhatsApp.\n'),
                TextSpan(
                  text: '$maskedPhone  ',
                  style: AyarTheme.body.copyWith(color: AyarTheme.gold),
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: InkWell(
                    onTap: _editPhone,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'Edit Here',
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.gold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_shakeAnimation.value, 0),
              child: child,
            );
          },
          child:
              widget.inlineBoxes
                  ? OtpBoxes(
                    onChanged: notifier.setOtp,
                    onCompleted: notifier.setOtp,
                  )
                  : Column(
                    children: [
                      AyarTextField(
                        controller: _displayPhoneController,
                        enabled: false,
                        prefix: const FlagPrefix(),
                        suffix: GestureDetector(
                          onTap: _editPhone,
                          child: Text(
                            'Edit Here',
                            style: AyarTheme.body.copyWith(
                              color: AyarTheme.gold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AyarTextField(
                        controller: _fieldController,
                        hintText: 'Enter OTP',
                        onChanged: notifier.setOtp,
                      ),
                    ],
                  ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              timerText,
              style: AyarTheme.body.copyWith(color: AyarTheme.textSecondary),
            ),
            TextButton(
              onPressed: authState.canResend ? _resend : null,
              child: Text(
                'Resend',
                style: AyarTheme.body.copyWith(
                  color:
                      authState.canResend
                          ? AyarTheme.gold
                          : AyarTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AyarButton(
          label: 'Verify',
          onPressed:
              authState.isOtpComplete ? () => _onVerify(authState) : null,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
