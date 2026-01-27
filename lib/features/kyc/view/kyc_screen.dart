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
import 'package:ayar_app/widgets/star_pattern_background.dart';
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
        loading = kycState.requestingMobileVerification || kycState.isLoading;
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
                      // Header
                      Row(
                        children: [
                          // Pill-shaped back button
                          InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                // Responsive padding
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

                      SizedBox(height: 24.h), // Responsive spacing
                      _ProgressBadge(step: kycState.step),
                      SizedBox(height: 32.h), // Responsive spacing
                      // Content Column
                      _KycStageContent(
                        kycState: kycState,
                        phoneController: _phoneController,
                        emailController: _emailController,
                        civilIdNumberController: _civilIdNumberController,
                        otpController: _otpController,
                        onSendEmailOtp: _sendEmailOtp,
                      ),

                      SizedBox(height: 32.h), // Responsive spacing
                      // Primary Button
                      AyarButton(
                        label: buttonLabel,
                        onPressed: onPressed,
                        loading: loading,
                      ),

                      SizedBox(height: 100.h), // Responsive spacing
                      // Skip Text (below Verify button)
                      if (kycState.step !=
                          KycStepState.tier2CompletedTier3Requested)
                        Center(
                          child: InkWell(
                            onTap: () {
                              ref
                                  .read(appSessionControllerProvider.notifier)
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
                                fontSize: 18,
                                height: 34 / 18,
                                letterSpacing: 18 * 0.04,
                                color: AyarTheme.gold,
                              ),
                            ),
                          ),
                        ),

                      SizedBox(height: 24.h), // Responsive spacing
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
  const _ProgressBadge({required this.step});

  final KycStepState step;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160.w, // Responsive width
      height: 160.h, // Responsive height
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(160.w), // Responsive size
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
  final KycStepState step;
  _RingPainter({required this.step});

  @override
  void paint(Canvas canvas, Size size) {
    final base =
        Paint()
          ..color = AyarTheme.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5; // Thin circle
    final rect = Offset.zero & size;
    canvas.drawArc(rect.deflate(12), 0, 2 * math.pi, false, base);

    // Partial gold arc logic
    double sweepAngle = 0.0;
    switch (step) {
      case KycStepState.tier1OtpVerifiedEmailPending:
        sweepAngle = math.pi / 2;
        break;
      case KycStepState.tier1Completed:
        sweepAngle = math.pi;
        break;
      case KycStepState.tier2UploadCivilId:
        sweepAngle = math.pi * 1.2;
        break;
      case KycStepState.tier2EnterMobileId:
      case KycStepState.tier2MobileIdRequestSent:
        sweepAngle = math.pi * 1.5;
        break;
      case KycStepState.tier2CompletedCanRequestTier3:
      case KycStepState.tier2CompletedTier3Requested:
        sweepAngle = 2 * math.pi; // Full circle
        break;
    }

    final progress =
        Paint()
          ..shader = const LinearGradient(
            colors: [AyarTheme.gold, AyarTheme.goldDim],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth =
              3 // Thicker than base but still elegant
          ..strokeCap = StrokeCap.round;

    // Start from top (-pi/2)
    canvas.drawArc(rect.deflate(12), -math.pi / 2, sweepAngle, false, progress);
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
                  style: AyarTheme.title.copyWith(fontSize: 20),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final civilIdLabel =
        kycState.civilIdFileName?.isNotEmpty == true
            ? kycState.civilIdFileName!
            : 'Upload Civil ID';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Icon(
            Icons.cloud_upload_outlined,
            color: AyarTheme.textSecondary,
            size: 48,
          ),
        ),
        SizedBox(height: 16.h), // Responsive spacing
        InkWell(
          onTap: () => _showImagePickerOptions(context, ref),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AyarTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AyarTheme.outline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    civilIdLabel,
                    style: AyarTheme.body.copyWith(
                      color:
                          kycState.civilIdFileName != null
                              ? AyarTheme.textPrimary
                              : AyarTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (kycState.civilIdFileName != null)
                  const Icon(
                    Icons.check_circle,
                    color: AyarTheme.success,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Removed Proceed button here as it's handled by main button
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
          style: TextStyle(color: AyarTheme.textSecondary),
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
