import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import 'package:ayar_app/features/auth/model/login_sheet_result.dart';
import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/auth/repository/auth_repository.dart';
import 'package:ayar_app/features/auth/utils/kyc_requirement.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/widgets/otp_boxes.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuickLoginSheet extends ConsumerStatefulWidget {
  const QuickLoginSheet({super.key, this.initialPhone, this.onSkip});

  final String? initialPhone;
  final VoidCallback? onSkip;

  @override
  ConsumerState<QuickLoginSheet> createState() => _QuickLoginSheetState();
}

enum _QuickLoginStage { phone, otp }

class _QuickLoginSheetState extends ConsumerState<QuickLoginSheet> {
  late final TextEditingController _phoneController;
  late final FocusNode _otpFocusNode;
  bool _sendingOtp = false;
  bool _verifyingOtp = false;
  _QuickLoginStage _stage = _QuickLoginStage.phone;

  @override
  void initState() {
    super.initState();
    final initialPhone =
        widget.initialPhone ?? ref.read(authFlowControllerProvider).phoneNumber;
    _phoneController = TextEditingController(text: initialPhone);
    _otpFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(authFlowControllerProvider.notifier).updatePhone(initialPhone);
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    FocusScope.of(context).unfocus();
    final notifier = ref.read(authFlowControllerProvider.notifier);
    notifier.updatePhone(_phoneController.text);
    if (!notifier.validatePhone()) return;
    if (_sendingOtp) return;
    setState(() => _sendingOtp = true);
    final authRepo = ref.read(authRepositoryProvider);
    final country = ref.read(countryControllerProvider).selected;
    try {
      await authRepo.sendOtp(
        _phoneController.text,
        dialCode: country.normalizedDialCode,
      );
      if (!mounted) return;
      notifier.initializeOtpFlow(
        phoneNumber: _phoneController.text,
        inlineBoxes: true,
      );
      setState(() => _stage = _QuickLoginStage.otp);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('OTP sent'),
          backgroundColor: AyarTheme.surface,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      await showApiErrorDialog(
        context,
        message: 'Failed to send OTP. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _sendingOtp = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();
    final authState = ref.read(authFlowControllerProvider);
    if (!authState.isOtpComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter the full OTP.'),
          backgroundColor: AyarTheme.warning,
        ),
      );
      return;
    }
    if (_verifyingOtp) return;
    setState(() => _verifyingOtp = true);
    final authRepo = ref.read(authRepositoryProvider);
    final session = ref.read(appSessionControllerProvider.notifier);
    final country = ref.read(countryControllerProvider).selected;
    try {
      final result = await authRepo.verifyOtp(
        phoneNumber: authState.phoneNumber,
        otp: authState.otpCode,
        dialCode: country.normalizedDialCode,
      );
      await session.setAuthToken(result.token);
      await session.markLoggedIn();
      final kycCheck = await checkKycRequirement(ref: ref, token: result.token);
      if (!mounted) return;
      Navigator.of(context).pop(
        LoginSheetResult(
          phoneNumber: authState.phoneNumber,
          kycRequired: kycCheck.kycRequired,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      await showApiErrorDialog(
        context,
        message: 'Invalid OTP. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _verifyingOtp = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authFlowControllerProvider);
    final notifier = ref.read(authFlowControllerProvider.notifier);
    final countryState = ref.watch(countryControllerProvider);
    final country = countryState.selected;
    final media = MediaQuery.of(context);
    final keyboardHeight = media.viewInsets.bottom;
    final maxHeight = media.size.height * 0.72;
    final availableHeight = media.size.height - keyboardHeight;
    final height =
        keyboardHeight > 0
            ? math.min(availableHeight * 0.9, maxHeight)
            : maxHeight;
    final isOtpStage = _stage == _QuickLoginStage.otp;
    final Widget primaryButton =
        isOtpStage
            ? AyarButton(
              label: 'Verify',
              onPressed:
                  authState.isOtpComplete && !_verifyingOtp ? _verifyOtp : null,
              loading: _verifyingOtp,
              expanded: false,
            )
            : AyarButton(
              label: 'Verify',
              onPressed:
                  authState.isPhoneValid && !_sendingOtp ? _requestOtp : null,
              loading: _sendingOtp,
              expanded: false,
            );
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        constraints: BoxConstraints(maxHeight: height),
        decoration: const BoxDecoration(
          color: Color(0xFF404040),
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 6,
              decoration: BoxDecoration(
                color: AyarTheme.gold,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(bottom: keyboardHeight > 0 ? 20 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'QUICK LOGIN',
                      style: AyarTheme.title.copyWith(
                        color: AyarTheme.gold,
                        fontSize: 18,
                        letterSpacing: 0.72,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: height * 0.26,
                      child: Image.asset(
                        'assets/images/quick_login_icon.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 20),
                    if (_stage == _QuickLoginStage.phone) ...[
                      Text(
                        'Please enter your phone number to continue.',
                        style: AyarTheme.body.copyWith(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'We will share you a confirmation code.',
                        style: AyarTheme.body.copyWith(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      Text(
                        'Please enter the OTP we shared with you.',
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (_stage == _QuickLoginStage.phone) ...[
                      AyarTextField(
                        controller: _phoneController,
                        hintText: 'Phone No.',
                        prefix: const CountrySelector(showDialCode: false),
                        isPhone: true,
                        maxLength: 8,
                        backgroundColor: const Color(0xFFF312F30),
                        borderless: true,
                        onChanged: (value) {
                          notifier
                            ..updatePhone(value)
                            ..clearError();
                        },
                        errorText: authState.errorMessage,
                      ),
                      const SizedBox(height: 20),
                    ] else ...[
                      const SizedBox(height: 12),
                      Text(
                        "We've shared an OTP via WhatsApp\non ${country.displayDialCode} ${authState.phoneNumber}.",
                        textAlign: TextAlign.center,
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _stage = _QuickLoginStage.phone;
                          });
                          notifier
                            ..clearOtp()
                            ..clearError();
                        },
                        child: Text(
                          'Edit Here',
                          style: AyarTheme.body.copyWith(
                            color: AyarTheme.gold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OtpBoxes(
                        focusNode: _otpFocusNode,
                        onChanged: notifier.setOtp,
                        onCompleted: notifier.setOtp,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(width: 200, child: primaryButton),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(appSessionControllerProvider.notifier).markLoggedIn();
                widget.onSkip?.call();
              },
              child: Text(
                'SKIP',
                style: AyarTheme.body.copyWith(
                  color: const Color(0xFFFBE896),
                  letterSpacing: 0.72,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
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
