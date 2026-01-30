import 'dart:io';
import 'dart:math' as math;

import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/otp_boxes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _civilIdNumberController;
  late final TextEditingController _otpController;

  @override
  void initState() {
    super.initState();
    final initialEmail = ref.read(kycControllerProvider).email;
    _emailController = TextEditingController(text: initialEmail)
      ..addListener(_onEmailChanged);
    final country = ref.read(countryControllerProvider).selected;
    _phoneController = TextEditingController(
      text: _formatDisplayPhone(country.displayDialCode, widget.phoneNumber),
    );
    _civilIdNumberController =
        TextEditingController()..addListener(_onCivilIdChanged);
    _otpController = TextEditingController();

    // Load initial status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(kycControllerProvider.notifier).loadKycStatus();
    });
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_onEmailChanged)
      ..dispose();
    _phoneController.dispose();
    _civilIdNumberController
      ..removeListener(_onCivilIdChanged)
      ..dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _onEmailChanged() {
    ref.read(kycControllerProvider.notifier).updateEmail(_emailController.text);
  }

  void _onCivilIdChanged() {
    ref
        .read(kycControllerProvider.notifier)
        .updateCivilIdNumber(_civilIdNumberController.text);
  }

  String _formatDisplayPhone(String dialCode, String phoneNumber) {
    final normalizedDial = dialCode.replaceAll(RegExp(r'\s+'), '');
    final normalizedNumber = phoneNumber.replaceAll(RegExp(r'\s+'), '').trim();
    if (normalizedNumber.isEmpty) return normalizedDial;
    if (normalizedNumber.startsWith(normalizedDial)) {
      final rest = normalizedNumber.substring(normalizedDial.length);
      return rest.isEmpty ? normalizedDial : '$normalizedDial $rest';
    }
    final dialWithoutPlus = normalizedDial.replaceFirst('+', '');
    if (dialWithoutPlus.isNotEmpty &&
        normalizedNumber.startsWith(dialWithoutPlus)) {
      final rest = normalizedNumber.substring(dialWithoutPlus.length);
      return rest.isEmpty ? normalizedDial : '$normalizedDial $rest';
    }
    return '$normalizedDial $normalizedNumber';
  }

  Future<void> _sendEmailOtp() async {
    FocusScope.of(context).unfocus();
    final state = ref.read(kycControllerProvider);
    if (!state.isValidEmail) {
      _showToast('Enter a valid email first');
      return;
    }
    final success = await ref.read(kycControllerProvider.notifier).sendOtp();
    if (!mounted) return;
    if (success) {
      _showToast('Email OTP sent');
    } else {
      // Error handled by listener
    }
  }

  Future<void> _verifyEmail(KycState state) async {
    if (!state.isValidEmail) {
      _shakeInvalid();
      return;
    }
    if (_otpController.text.isEmpty) {
      _showToast('Please enter OTP');
      return;
    }
    await ref
        .read(kycControllerProvider.notifier)
        .verifyEmail(_otpController.text);
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AyarTheme.surface,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w), // Responsive margin
      ),
    );
  }

  void _showError(String message) {
    showApiErrorDialog(context, message: message);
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

    // Listen for errors
    ref.listen(kycControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _showError(next.errorMessage!);
      }
    });

    final countryState = ref.watch(countryControllerProvider);
    final country = countryState.selected;
    final expectedPhone = _formatDisplayPhone(
      country.displayDialCode,
      widget.phoneNumber,
    );
    if (_phoneController.text != expectedPhone) {
      _phoneController.text = expectedPhone;
    }
    // Pre-fill email from API when loaded and field is empty
    if (kycState.email.trim().isNotEmpty &&
        _emailController.text.trim().isEmpty) {
      _emailController.text = kycState.email;
    }

    // Determine button label and action based on state
    String buttonLabel = 'Proceed';
    VoidCallback? onPressed;
    bool loading = kycState.isLoading;
    final notifier = ref.read(kycControllerProvider.notifier);

    switch (kycState.step) {
      case KycStepState.tier1OtpVerifiedEmailPending:
        buttonLabel = 'Verify';
        onPressed = kycState.isValidEmail ? () => _verifyEmail(kycState) : null;
        break;
      case KycStepState.tier1Completed:
        buttonLabel = 'Proceed to Tier 2 Verification';
        onPressed = notifier.proceedToTier2;
        break;
      case KycStepState.tier2UploadCivilId:
        buttonLabel = 'Proceed';
        onPressed =
            kycState.canProceedFromCivilId ? notifier.proceedFromCivilId : null;
        break;
      case KycStepState.tier2EnterMobileId:
        buttonLabel = 'Proceed';
        onPressed =
            kycState.hasCivilIdNumber
                ? notifier.requestMobileVerification
                : null;
        break;
      case KycStepState.tier2MobileIdRequestSent:
        buttonLabel = 'Proceed';
        onPressed = () => notifier.checkMobileIdAuthorization();
        loading = kycState.isLoading;
        break;
      case KycStepState.tier2CompletedCanRequestTier3:
        buttonLabel = 'Request Tier 3 Verification';
        onPressed = notifier.requestTier3Verification;
        break;
      case KycStepState.tier2CompletedTier3Requested:
        buttonLabel = 'Requested for Tier 3 Approval';
        onPressed = null; // Disabled
        break;
    }

    final isTier2VerifiedStep =
        kycState.step == KycStepState.tier2CompletedCanRequestTier3 ||
        kycState.step == KycStepState.tier2CompletedTier3Requested;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/onboarding_screen_background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child:
              isTier2VerifiedStep
                  ? _Tier2VerifiedBody(
                    phoneController: _phoneController,
                    civilIdNumberController: _civilIdNumberController,
                    kycState: kycState,
                  )
                  : LayoutBuilder(
                    builder: (context, constraints) {
                      final bottomInset =
                          MediaQuery.of(context).viewInsets.bottom;
                      final minHeight = math.max(
                        constraints.maxHeight - bottomInset,
                        0.0,
                      );
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          24,
                          24,
                          24 + bottomInset,
                        ),
                        physics: const BouncingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: minHeight),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Header
                              Row(
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(24),
                                    onTap: () => Navigator.of(context).pop(),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AyarTheme.surface,
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Complete Your KYC',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: AyarTheme.primaryFontFamily,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 32,
                                      height: 1.0,
                                      letterSpacing: 0,
                                      color: AyarTheme.textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                              SizedBox(height: 24.h),
                              _ProgressBadge(step: kycState.step),
                              SizedBox(
                                height:
                                    kycState.step ==
                                            KycStepState.tier2UploadCivilId
                                        ? 36.h
                                        : 32.h,
                              ),
                              _KycStageContent(
                                kycState: kycState,
                                phoneController: _phoneController,
                                emailController: _emailController,
                                civilIdNumberController:
                                    _civilIdNumberController,
                                otpController: _otpController,
                                onSendEmailOtp: _sendEmailOtp,
                              ),
                              SizedBox(
                                height:
                                    kycState.step ==
                                            KycStepState.tier2UploadCivilId
                                        ? 34.h
                                        : 32.h,
                              ),
                              if (kycState.step ==
                                  KycStepState.tier2UploadCivilId)
                                _UploadStepProceedButton(
                                  onPressed:
                                      kycState.canProceedFromCivilId
                                          ? onPressed
                                          : null,
                                  loading: loading,
                                )
                              else
                                AyarButton(
                                  label: buttonLabel,
                                  onPressed: onPressed,
                                  loading: loading,
                                ),
                              SizedBox(height: 100.h),
                              if (kycState.step !=
                                  KycStepState.tier2CompletedTier3Requested)
                                Center(
                                  child: InkWell(
                                    onTap: () {
                                      ref
                                          .read(
                                            appSessionControllerProvider
                                                .notifier,
                                          )
                                          .markLoggedIn();
                                      Navigator.of(
                                        context,
                                      ).pushReplacementNamed(AppRouter.main);
                                    },
                                    child: Text(
                                      'SKIP',
                                      style: TextStyle(
                                        fontFamily: AyarTheme.primaryFontFamily,
                                        fontWeight: FontWeight.w700,
                                        fontSize:
                                            kycState.step ==
                                                    KycStepState
                                                        .tier2UploadCivilId
                                                ? 18
                                                : 18,
                                        height: 34 / 18,
                                        letterSpacing: 18 * 0.04,
                                        color: AyarTheme.gold,
                                      ),
                                    ),
                                  ),
                                ),
                              SizedBox(height: 24.h),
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

// Tier 2 Verified exact UI (tier2CompletedCanRequestTier3 / tier2CompletedTier3Requested)
class _Tier2VerifiedBody extends ConsumerWidget {
  const _Tier2VerifiedBody({
    required this.phoneController,
    required this.civilIdNumberController,
    required this.kycState,
  });

  final TextEditingController phoneController;
  final TextEditingController civilIdNumberController;
  final KycState kycState;

  static const Color _tier2Gold = Color(0xFFFEE592);
  static const Color _darkFill = Color(0xFF2B292A);
  static const Color _fieldTextColor = Color(0xFFA6A6A6);
  static const Color _uploadIconColor = Color(0xFFCFCFCF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycControllerProvider.notifier);
    final tier3Requested =
        kycState.step == KycStepState.tier2CompletedTier3Requested;
    final phoneDisplay =
        phoneController.text.isEmpty ? '+965 12345678' : phoneController.text;
    final emailDisplay =
        kycState.email.trim().isNotEmpty
            ? kycState.email
            : (kycState.kycStatus?.email?.trim().isNotEmpty == true
                ? kycState.kycStatus!.email!
                : '');
    final fileName =
        kycState.civilIdFileName?.isNotEmpty == true
            ? kycState.civilIdFileName!
            : 'Screenshot123.png';
    final idDisplay =
        civilIdNumberController.text.trim().isEmpty
            ? '1234567891234'
            : civilIdNumberController.text;
    final horizontalPadding = 24.0 * 2;
    final contentWidth = MediaQuery.sizeOf(context).width - horizontalPadding;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header (same as rest of KYC screen: pill back + title)
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AyarTheme.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Complete Your KYC',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 32,
                  height: 1.0,
                  letterSpacing: 0,
                  color: AyarTheme.textPrimary,
                ),
              ),
              const Spacer(),
            ],
          ),
          SizedBox(height: 24.h),
          // 2) Tier Badge (130x130, gold ring, watermark, TIER 2 / VERIFIED)
          SizedBox(
            width: 130,
            height: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                    border: Border.all(color: _tier2Gold, width: 4),
                  ),
                ),
                Opacity(
                  opacity: 0.2,
                  child: Image.asset(
                    'assets/icons/tier2.png',
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'TIER 2',
                      style: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 24,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'VERIFIED',
                      style: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 24,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          // 3) Country flag (49x26)
          Center(
            child: Image.asset(
              'assets/icons/flag_kuwait.png',
              width: 49,
              height: 26,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => const SizedBox(width: 49, height: 26),
            ),
          ),
          const SizedBox(height: 20),
          // 4) Phone field
          _Tier2DarkField(
            width: contentWidth,
            height: 54,
            child: Center(
              child: Text(
                phoneDisplay,
                style: const TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontSize: 24,
                  color: _fieldTextColor,
                ),
              ),
            ),
          ),
          if (emailDisplay.isNotEmpty) ...[
            const SizedBox(height: 26),
            _Tier2DarkField(
              width: contentWidth,
              height: 54,
              child: Center(
                child: Text(
                  emailDisplay,
                  style: const TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 24,
                    color: _fieldTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          const SizedBox(height: 26),
          // 5) Upload icon (43x42)
          Center(
            child: Image.asset(
              'assets/icons/upload_icon.png',
              width: 43,
              height: 42,
              fit: BoxFit.contain,
              color: _uploadIconColor,
              errorBuilder:
                  (_, __, ___) => Icon(
                    Icons.cloud_upload_outlined,
                    size: 42,
                    color: _uploadIconColor,
                  ),
            ),
          ),
          const SizedBox(height: 19),
          // 6) File name field
          _Tier2DarkField(
            width: contentWidth,
            height: 45,
            child: Center(
              child: Text(
                fileName,
                style: const TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontSize: 24,
                  color: _fieldTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 27),
          // 7) Two circular action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Tier2CircleButton(
                size: 65,
                iconPath: 'assets/icons/Mobile_id_icon.png',
              ),
              const SizedBox(width: 14),
              _Tier2CircleButton(
                size: 65,
                iconPath: 'assets/icons/civil_id_icon.png',
              ),
            ],
          ),
          const SizedBox(height: 21),
          // 8) ID number field
          _Tier2DarkField(
            width: contentWidth,
            height: 45,
            child: Center(
              child: Text(
                idDisplay,
                style: const TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontSize: 24,
                  color: _fieldTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          // 9) SKIP
          Center(
            child: TextButton(
              onPressed: () {
                ref.read(appSessionControllerProvider.notifier).markLoggedIn();
                Navigator.of(context).pushReplacementNamed(AppRouter.main);
              },
              child: Text(
                'SKIP',
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 21,
                  letterSpacing: 1,
                  color: _tier2Gold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          // 10) Request Tier 3 Verification (outlined)
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // We use 80% of the screen width or max 400, min 180
                double buttonWidth = (constraints.maxWidth * 0.9).clamp(
                  180.0,
                  400.0,
                );
                return SizedBox(
                  width: buttonWidth,
                  height: 46,
                  child: OutlinedButton(
                    onPressed:
                        (tier3Requested || kycState.isLoading)
                            ? null
                            : () async {
                              final success =
                                  await notifier.requestTier3Verification();
                              if (!context.mounted) return;
                              if (success) {
                                await Future<void>.delayed(
                                  const Duration(milliseconds: 1200),
                                );
                                if (!context.mounted) return;
                                Navigator.of(
                                  context,
                                ).pushReplacementNamed(AppRouter.main);
                              }
                            },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: _tier2Gold, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      foregroundColor: _tier2Gold,
                    ),
                    child:
                        kycState.isLoading
                            ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _tier2Gold,
                              ),
                            )
                            : Text(
                              tier3Requested
                                  ? 'Requested for Tier 3 Approval'
                                  : 'Request Tier 3 Verification',
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 24,
                                color: _tier2Gold,
                              ),
                            ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Tier2DarkField extends StatelessWidget {
  const _Tier2DarkField({
    required this.width,
    required this.height,
    required this.child,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _Tier2VerifiedBody._darkFill,
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}

class _Tier2CircleButton extends StatelessWidget {
  const _Tier2CircleButton({required this.size, required this.iconPath});

  final double size;
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: _Tier2VerifiedBody._darkFill,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Image.asset(
          iconPath,
          width: size * 0.6,
          height: size * 0.6,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _ProgressBadge extends StatelessWidget {
  const _ProgressBadge({required this.step});

  final KycStepState step;

  @override
  Widget build(BuildContext context) {
    final side = 160.w.clamp(120.0, 200.0);
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(side),
            painter: _RingPainter(step: step),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _titleForStep(step),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 32,
                  height: 1.0,
                  letterSpacing: 0,
                  color: AyarTheme.textPrimary,
                ),
              ),
              Text(
                _subtitleForStep(step),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 32,
                  height: 1.0,
                  letterSpacing: 0,
                  color: AyarTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _titleForStep(KycStepState step) {
    switch (step) {
      case KycStepState.tier1OtpVerifiedEmailPending:
        return 'OTP';
      case KycStepState.tier1Completed:
        return 'TIER 1';
      case KycStepState.tier2UploadCivilId:
        return 'UPLOAD';
      case KycStepState.tier2EnterMobileId:
      case KycStepState.tier2MobileIdRequestSent:
        return 'VERIFY';
      case KycStepState.tier2CompletedCanRequestTier3:
      case KycStepState.tier2CompletedTier3Requested:
        return 'TIER 2';
    }
  }

  String _subtitleForStep(KycStepState step) {
    switch (step) {
      case KycStepState.tier1OtpVerifiedEmailPending:
        return 'VERIFIED';
      case KycStepState.tier1Completed:
        return 'VERIFIED';
      case KycStepState.tier2UploadCivilId:
        return 'CIVIL ID';
      case KycStepState.tier2EnterMobileId:
      case KycStepState.tier2MobileIdRequestSent:
        return 'MOBILE ID';
      case KycStepState.tier2CompletedCanRequestTier3:
      case KycStepState.tier2CompletedTier3Requested:
        return 'VERIFIED';
    }
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.step});

  final KycStepState step;

  /// Number of progress segments; each step fills one more segment (equally distributed).
  static const int _progressSegments = 6;

  /// Inset from badge edge so ring is clearly visible and centered.
  static const double _ringInset = 14;

  /// Progress index 0.._progressSegments for each step (same index = same arc length).
  static int _progressIndexForStep(KycStepState s) {
    switch (s) {
      case KycStepState.tier1OtpVerifiedEmailPending:
        return 1;
      case KycStepState.tier1Completed:
        return 2;
      case KycStepState.tier2UploadCivilId:
        return 3;
      case KycStepState.tier2EnterMobileId:
      case KycStepState.tier2MobileIdRequestSent:
        return 4;
      case KycStepState.tier2CompletedCanRequestTier3:
      case KycStepState.tier2CompletedTier3Requested:
        return _progressSegments;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Use square region centered in size so the circle is never elliptical.
    final side = math.min(size.width, size.height);
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );
    final rectDeflated = rect.deflate(_ringInset);

    // Base ring: full circle, thin, same for all steps.
    final base =
        Paint()
          ..color = AyarTheme.surface.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
    canvas.drawArc(rectDeflated, 0, 2 * math.pi, false, base);

    // Gold progress arc: start from top (-pi/2), sweep equally per step.
    final index = _progressIndexForStep(step);
    final sweepAngle = (index / _progressSegments) * 2 * math.pi;

    final progress =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AyarTheme.gold, AyarTheme.goldDim],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(rectDeflated, -math.pi / 2, sweepAngle, false, progress);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.step != step;
}

class _KycStageContent extends ConsumerWidget {
  const _KycStageContent({
    required this.kycState,
    required this.phoneController,
    required this.emailController,
    required this.civilIdNumberController,
    required this.otpController,
    required this.onSendEmailOtp,
  });

  final KycState kycState;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController civilIdNumberController;
  final TextEditingController otpController;
  final Future<void> Function() onSendEmailOtp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (kycState.step) {
      case KycStepState.tier1OtpVerifiedEmailPending:
        return _State1Content(
          phoneController: phoneController,
          emailController: emailController,
          otpController: otpController,
          kycState: kycState,
          onSendEmailOtp: onSendEmailOtp,
        );
      case KycStepState.tier1Completed:
        return _State2Content(
          phoneController: phoneController,
          emailController: emailController,
        );
      case KycStepState.tier2UploadCivilId:
        return _State3Content(kycState: kycState);
      case KycStepState.tier2EnterMobileId:
        return _State4Content(
          civilIdNumberController: civilIdNumberController,
          kycState: kycState,
        );
      case KycStepState.tier2MobileIdRequestSent:
        return _State5Content(civilIdNumberController: civilIdNumberController);
      case KycStepState.tier2CompletedCanRequestTier3:
      case KycStepState.tier2CompletedTier3Requested:
        return _State6And7Content(
          phoneController: phoneController,
          kycState: kycState,
        );
    }
  }
}

// State 1: Phone OTP verified, Email OTP pending
class _State1Content extends StatelessWidget {
  const _State1Content({
    required this.phoneController,
    required this.emailController,
    required this.otpController,
    required this.kycState,
    required this.onSendEmailOtp,
  });

  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController otpController;
  final KycState kycState;
  final Future<void> Function() onSendEmailOtp;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Phone Section
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/flag_kuwait.png',
              height: 28,
              width: 40,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 8),
            Image.asset(
              'assets/icons/yellow_tick.png',
              height: 20,
              width: 20,
              fit: BoxFit.contain,
            ),
          ],
        ),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: phoneController,
          enabled: false,
          textStyle: const TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 24,
            height: 18 / 24,
            letterSpacing: 0,
          ),
        ),

        SizedBox(height: 16.h), // Responsive spacing
        // Email Section
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/email_icon.png',
              height: 32,
              width: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Image.asset(
              'assets/icons/tick_icon.png',
              height: 22,
              width: 22,
              fit: BoxFit.contain,
            ),
          ],
        ),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: emailController,
          hintText: 'Enter your email',
          keyboardType: TextInputType.emailAddress,
          suffix: TextButton(
            onPressed: kycState.sending ? null : onSendEmailOtp,
            child:
                kycState.sending
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Text(
                      'Send OTP',
                      style: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontWeight: FontWeight.w400,
                        fontSize: 24,
                        height: 18 / 24,
                        letterSpacing: 0,
                        color: AyarTheme.gold,
                      ),
                    ),
          ),
          textStyle: const TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 24,
            height: 18 / 24,
            letterSpacing: 0,
          ),
        ),

        SizedBox(height: 16.h), // Responsive spacing
        // OTP Section
        if (kycState.lastOtpSentAt != null) ...[
          Text(
            'Enter OTP',
            style: TextStyle(
              color: AyarTheme.textSecondary,
              fontSize: 18.sp,
              fontWeight: FontWeight.w400,
              fontFamily: AyarTheme.primaryFontFamily,
            ),
          ),
          SizedBox(height: 8.h), // Responsive spacing
          SizedBox(height: 8.h), // Responsive spacing
          OtpBoxes(controller: otpController, onCompleted: (_) {}),
        ],
      ],
    );
  }
}

// State 2: Tier 1 completed
class _State2Content extends StatelessWidget {
  const _State2Content({
    required this.phoneController,
    required this.emailController,
  });

  final TextEditingController phoneController;
  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Phone Section
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/flag_kuwait.png',
              height: 28,
              width: 40,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 8),
            Image.asset(
              'assets/icons/yellow_tick.png',
              height: 20,
              width: 20,
              fit: BoxFit.contain,
            ),
          ],
        ),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: phoneController,
          enabled: false,
          textStyle: const TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 24,
            height: 18 / 24,
            letterSpacing: 0,
          ),
        ),

        SizedBox(height: 16.h), // Responsive spacing
        // Email Section
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/email_icon.png',
              height: 32,
              width: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Image.asset(
              'assets/icons/tick_icon.png',
              height: 22,
              width: 22,
              fit: BoxFit.contain,
            ),
          ],
        ),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: emailController,
          enabled: false,
          suffix: Image.asset(
            'assets/icons/tick_icon.png',
            height: 22,
            width: 22,
            fit: BoxFit.contain,
          ),
          textStyle: const TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 24,
            height: 18 / 24,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

/// Gold pill "Proceed" button for the Upload Civil ID step (match spec).
class _UploadStepProceedButton extends StatelessWidget {
  const _UploadStepProceedButton({
    required this.onPressed,
    required this.loading,
  });

  final VoidCallback? onPressed;
  final bool loading;

  static const Color _goldPillFill = Color(0xFFFEE592);
  static const Color _goldPillText = Color(0xFF2B292A);

  @override
  Widget build(BuildContext context) {
    final enabled = !loading && onPressed != null;
    return Center(
      child: SizedBox(
        height: 45,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(19),
            child: Opacity(
              opacity: enabled ? 1 : 0.6,
              child: Container(
                constraints: BoxConstraints(minWidth: 195, maxWidth: 260),
                padding: const EdgeInsets.symmetric(horizontal: 32),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _goldPillFill,
                  borderRadius: BorderRadius.circular(19),
                ),
                child:
                    loading
                        ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _goldPillText,
                          ),
                        )
                        : Text(
                          'Proceed',
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            fontWeight: FontWeight.w600,
                            fontSize: 24,
                            color: _goldPillText,
                          ),
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// State 3: Tier 2, Step 1: Upload Civil ID
class _State3Content extends ConsumerWidget {
  const _State3Content({required this.kycState});

  final KycState kycState;

  Future<void> _pickImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final notifier = ref.read(kycControllerProvider.notifier);

    // Check permissions
    PermissionStatus status;
    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
      if (status.isPermanentlyDenied || status.isDenied) {
        // Fallback for older Android if needed
      }
    }

    if (status.isGranted || status.isLimited) {
      try {
        final picker = ImagePicker();
        final XFile? image = await picker.pickImage(source: source);
        if (image != null) {
          notifier.setCivilIdFile(File(image.path));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Selected: ${image.name}'),
                backgroundColor: AyarTheme.surface,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error picking image: $e'),
              backgroundColor: AyarTheme.danger,
            ),
          );
        }
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Permission denied. Please enable in settings.',
            ),
            backgroundColor: AyarTheme.warning,
            action: SnackBarAction(
              label: 'Settings',
              onPressed: openAppSettings,
              textColor: AyarTheme.gold,
            ),
          ),
        );
      }
    }
  }

  void _showImagePickerOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AyarTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Upload Civil ID',
                  style: AyarTheme.title.copyWith(fontSize: 24),
                ),
                SizedBox(height: 24.h), // Responsive spacing
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _OptionButton(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(context, ref, ImageSource.camera);
                      },
                    ),
                    _OptionButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(context, ref, ImageSource.gallery);
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16.h), // Responsive spacing
              ],
            ),
          ),
        );
      },
    );
  }

  static const Color _darkFill = Color(0xFF2B292A);
  static const Color _placeholderGray = Color(0xFF767676);
  static const Color _uploadIconGray = Color(0xFFCFCFCF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final civilIdLabel =
        kycState.civilIdFileName?.isNotEmpty == true
            ? kycState.civilIdFileName!
            : 'Upload Civil ID';
    final contentWidth = MediaQuery.sizeOf(context).width - (24.0 * 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Upload icon (cloud) under the circle — 43×42, light gray, centered
        Center(
          child: Image.asset(
            'assets/icons/upload_icon.png',
            width: 43,
            height: 42,
            fit: BoxFit.contain,
            color: _uploadIconGray,
            errorBuilder:
                (_, __, ___) => Icon(
                  Icons.cloud_upload_outlined,
                  size: 42,
                  color: _uploadIconGray,
                ),
          ),
        ),
        SizedBox(height: 19.h),
        // Dark input field — #2B292A, radius 8, centered placeholder/filename
        Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showImagePickerOptions(context, ref),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: contentWidth,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _darkFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  civilIdLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 24,
                    color:
                        kycState.civilIdFileName != null
                            ? _uploadIconGray
                            : _placeholderGray,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AyarTheme.charcoal,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AyarTheme.outline),
        ),
        child: Column(
          children: [
            Icon(icon, color: AyarTheme.gold, size: 32),
            SizedBox(height: 8.h), // Responsive spacing
            Text(
              label,
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

// State 4: Tier 2, Step 2: Verify Mobile ID (before sending request)
class _State4Content extends ConsumerWidget {
  const _State4Content({
    required this.civilIdNumberController,
    required this.kycState,
  });

  final TextEditingController civilIdNumberController;
  final KycState kycState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Enter Civil ID Number',
          style: TextStyle(color: AyarTheme.textSecondary, fontSize: 24),
        ),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: civilIdNumberController,
          hintText: 'Enter 12-digit Civil ID',

          keyboardType: TextInputType.number,
          maxLength: 12,
          onChanged: (value) {
            // Trigger rebuild to update button state if needed,
            // though controller listener handles state update.
          },
        ),
      ],
    );
  }
}

// State 5: Tier 2, Step 2: Mobile ID request sent
class _State5Content extends StatelessWidget {
  const _State5Content({required this.civilIdNumberController});

  final TextEditingController civilIdNumberController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Mobile ID Request Sent',
          style: TextStyle(color: AyarTheme.gold, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16.h), // Responsive spacing
        const Text(
          'Please authorize the request in your Mobile ID app.',
          style: TextStyle(color: AyarTheme.textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        AyarTextField(controller: civilIdNumberController, enabled: false),
      ],
    );
  }
}

// State 6 & 7: Tier 2 Completed
class _State6And7Content extends StatelessWidget {
  const _State6And7Content({
    required this.phoneController,
    required this.kycState,
  });

  final TextEditingController phoneController;
  final KycState kycState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Phone Section
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/flag_kuwait.png',
              height: 28,
              width: 40,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 8),
            Image.asset(
              'assets/icons/yellow_tick.png',
              height: 20,
              width: 20,
              fit: BoxFit.contain,
            ),
          ],
        ),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: phoneController,
          enabled: false,
          textStyle: const TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 24,
            height: 18 / 24,
            letterSpacing: 0,
          ),
        ),

        SizedBox(height: 16.h), // Responsive spacing
        // Civil ID Section
        const Text('Civil ID', style: TextStyle(color: AyarTheme.gold)),
        SizedBox(height: 8.h), // Responsive spacing
        AyarTextField(
          controller: TextEditingController(text: kycState.civilIdNumber),
          enabled: false,
          suffix: const Icon(
            Icons.check_circle,
            color: AyarTheme.success,
            size: 18,
          ),
        ),

        if (kycState.step == KycStepState.tier2CompletedTier3Requested) ...[
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Tier 3 Verification Pending Approval',
              style: TextStyle(color: AyarTheme.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}
