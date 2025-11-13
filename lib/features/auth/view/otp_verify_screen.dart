import 'dart:async';

import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/widgets/otp_boxes.dart';
import 'package:flutter/material.dart';

class OtpVerifyScreen extends StatefulWidget {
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
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> with SingleTickerProviderStateMixin {
  String _code = '';
  late String _phone;
  late final TextEditingController _fieldController;
  late final TextEditingController _displayPhoneController;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;
  Timer? _timer;
  int _secondsLeft = 30;

  @override
  void initState() {
    super.initState();
    _phone = widget.phoneNumber;
    _fieldController = TextEditingController();
    _displayPhoneController = TextEditingController(text: '+965 ${widget.phoneNumber}');
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fieldController.dispose();
    _displayPhoneController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) {
        timer.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _editPhone() async {
    final updated = await widget.router.openLoginSheet(
      context: context,
      initialPhone: _phone,
      onSkip: _goToMain,
    );
    if (updated == null || !mounted) return;
    Navigator.of(context).pushReplacementNamed(
      AppRouter.otp,
      arguments: OtpArguments(phoneNumber: updated, inlineBoxes: widget.inlineBoxes),
    );
  }

  void _resend() {
    if (_secondsLeft > 0) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('OTP resent'),
        backgroundColor: AyarTheme.surface,
      ),
    );
    _startTimer();
  }

  void _onVerify() {
    final isValid = (_code.length == 6) || (!widget.inlineBoxes && _fieldController.text.length >= 4);
    if (!isValid) {
      _shakeController.forward(from: 0);
      return;
    }
    Navigator.of(context).pushNamed(
      AppRouter.kyc,
      arguments: KycArguments(phoneNumber: _phone),
    );
  }

  String get _timerText => '00:${_secondsLeft.toString().padLeft(2, '0')}';

  String get _maskedPhone {
    final digits = _phone.padRight(8, '0');
    final first = digits.substring(0, 4);
    final last = digits.substring(digits.length - 2);
    return '+965 $first••$last';
  }

  void _goToMain() {
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            children: [
              const TextSpan(text: 'We’ve shared an OTP via WhatsApp.\n'),
              TextSpan(
                text: '$_maskedPhone  ',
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
        const SizedBox(height: 24),
        AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_shakeAnimation.value, 0),
              child: child,
            );
          },
          child: widget.inlineBoxes
              ? OtpBoxes(
                  onChanged: (value) => setState(() => _code = value),
                  onCompleted: (value) => setState(() => _code = value),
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
                          style: AyarTheme.body.copyWith(color: AyarTheme.gold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AyarTextField(
                      controller: _fieldController,
                      hintText: 'Enter OTP',
                      onChanged: (value) => setState(() => _code = value),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _timerText,
              style: AyarTheme.body.copyWith(color: AyarTheme.textSecondary),
            ),
            TextButton(
              onPressed: _secondsLeft == 0 ? _resend : null,
              child: Text(
                'Resend',
                style: AyarTheme.body.copyWith(
                  color: _secondsLeft == 0 ? AyarTheme.gold : AyarTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AyarButton(
          label: 'Verify',
          onPressed: widget.inlineBoxes ? (_code.length == 6 ? _onVerify : null) : _onVerify,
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
