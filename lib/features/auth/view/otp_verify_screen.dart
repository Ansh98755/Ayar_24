import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/auth/model/login_sheet_result.dart';
import 'package:ayar_app/features/auth/repository/auth_repository.dart';
import 'package:ayar_app/features/auth/utils/kyc_requirement.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/device/service/device_registration_service.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/widgets/otp_boxes.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
  bool _verifying = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _fieldController = TextEditingController();
    final country = ref.read(countryControllerProvider).selected;
    _displayPhoneController = TextEditingController(
      text: '${country.displayDialCode} ${widget.phoneNumber}',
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
    final result = await widget.router.openLoginSheet(
      context: context,
      initialPhone: currentPhone,
      onSkip: _goToMain,
    );
    if (!mounted || result == null) return;
    if (!result.kycRequired) {
      _goToMain();
      return;
    }
    ref
        .read(authFlowControllerProvider.notifier)
        .initializeOtpFlow(
          phoneNumber: result.phoneNumber,
          inlineBoxes: widget.inlineBoxes,
        );
    Navigator.of(context).pushReplacementNamed(
      AppRouter.otp,
      arguments: OtpArguments(
        phoneNumber: result.phoneNumber,
        inlineBoxes: widget.inlineBoxes,
      ),
    );
  }

  Future<void> _resend() async {
    final state = ref.read(authFlowControllerProvider);
    if (!state.canResend || _resending) return;
    setState(() => _resending = true);
    final authRepo = ref.read(authRepositoryProvider);
    final country = ref.read(countryControllerProvider).selected;
    try {
      await authRepo.sendOtp(
        state.phoneNumber,
        dialCode: country.normalizedDialCode,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('OTP resent'),
          backgroundColor: AyarTheme.surface,
        ),
      );
      ref.read(authFlowControllerProvider.notifier).startTimer();
    } catch (_) {
      if (!mounted) return;
      await showApiErrorDialog(
        context,
        message: 'Failed to resend OTP. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _resending = false);
      }
    }
  }

  Future<void> _onVerify(AuthFlowState state) async {
    if (!state.isOtpComplete) {
      _shakeController.forward(from: 0);
      return;
    }
    if (_verifying) return;
    setState(() => _verifying = true);
    final authRepo = ref.read(authRepositoryProvider);
    final session = ref.read(appSessionControllerProvider.notifier);
    final country = ref.read(countryControllerProvider).selected;
    try {
      final result = await authRepo.verifyOtp(
        phoneNumber: state.phoneNumber,
        otp: state.otpCode,
        dialCode: country.normalizedDialCode,
      );
      await session.setAuthToken(result.token);
      await session.markLoggedIn();
      // Register device after successful login (runs in background)
      ref.read(deviceRegistrationServiceProvider).registerDevice();
      final kycCheck = await checkKycRequirement(
        ref: ref,
        token: result.token,
      );
      if (!kycCheck.kycRequired) {
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.main,
          (route) => false,
        );
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRouter.kyc,
        arguments: KycArguments(phoneNumber: state.phoneNumber),
      );
    } catch (error) {
      _shakeController.forward(from: 0);
      if (!mounted) return;
      await showApiErrorDialog(
        context,
        message: 'Invalid OTP. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _verifying = false);
      }
    }
  }

  String _timerText(int secondsLeft) =>
      '00:${secondsLeft.toString().padLeft(2, '0')}';

  String _maskedPhone(String phone, String displayDialCode) {
    final digits = phone.trim();
    if (digits.isEmpty) return displayDialCode;
    if (digits.length <= 4) return '$displayDialCode $digits';
    final first = digits.substring(0, 4);
    final last = digits.substring(digits.length - 2);
    return '$displayDialCode $first••$last';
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
    final countryState = ref.watch(countryControllerProvider);
    final country = countryState.selected;
    // Keep the visible phone field in sync with the current auth state.
    final currentDisplay = _displayPhoneController.text;
    final expectedDisplay = '${country.displayDialCode} ${authState.phoneNumber}';
    if (currentDisplay != expectedDisplay) {
      _displayPhoneController.text = expectedDisplay;
    }
    final maskedPhone = _maskedPhone(
      authState.phoneNumber,
      country.displayDialCode,
    );
    final timerText = _timerText(authState.secondsLeft);
    final notifier = ref.read(authFlowControllerProvider.notifier);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 24.h), // Responsive spacing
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
                      padding: EdgeInsets.only(left: 4.w), // Responsive padding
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
        SizedBox(height: 24.h), // Responsive spacing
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
                        prefix: const CountrySelector(enableSelection: false),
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
                      SizedBox(height: 16.h), // Responsive spacing
                      AyarTextField(
                        controller: _fieldController,
                        hintText: 'Enter OTP',
                        onChanged: notifier.setOtp,
                      ),
                    ],
                  ),
        ),
        SizedBox(height: 24.h), // Responsive spacing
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
          loading: _verifying,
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
              padding: EdgeInsets.symmetric(horizontal: 24.w), // Responsive padding
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
