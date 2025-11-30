import 'dart:math' as math;

import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/country_selector.dart';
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
  late final TextEditingController _civilIdNumberController;

  @override
  void initState() {
    super.initState();
    final initialEmail = ref.read(kycControllerProvider).email;
    _emailController = TextEditingController(text: initialEmail)
      ..addListener(_onEmailChanged);
    final country = ref.read(countryControllerProvider).selected;
    _phoneController = TextEditingController(
      text: '${country.displayDialCode} ${widget.phoneNumber}',
    );
    _civilIdNumberController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_onEmailChanged)
      ..dispose();
    _phoneController.dispose();
    _civilIdNumberController.dispose();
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
    ref.read(kycControllerProvider.notifier).verifyEmail();
    _showToast('Email verified. Tier 1 completed.');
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
    final countryState = ref.watch(countryControllerProvider);
    final country = countryState.selected;
    final expectedPhone =
        '${country.displayDialCode} ${widget.phoneNumber}';
    if (_phoneController.text != expectedPhone) {
      _phoneController.text = expectedPhone;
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
                      const SizedBox(height: 16),
                      Text(
                        'Complete Your KYC',
                        textAlign: TextAlign.center,
                        style: AyarTheme.title.copyWith(
                          fontSize: 20,
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _ProgressBadge(stage: kycState.stage),
                      const SizedBox(height: 32),
                      _KycStageContent(
                        kycState: kycState,
                        phoneController: _phoneController,
                        emailController: _emailController,
                        civilIdNumberController: _civilIdNumberController,
                        onSendEmailOtp: _sendEmailOtp,
                        onVerifyEmail: () => _verifyEmail(kycState),
                      ),
                      const SizedBox(height: 32),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            ref
                                .read(appSessionControllerProvider.notifier)
                                .markLoggedIn();
                            Navigator.of(
                              context,
                            ).pushReplacementNamed(AppRouter.main);
                          },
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
  const _ProgressBadge({required this.stage});

  final KycStage stage;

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
                _titleForStage(stage),
                style: AyarTheme.body.copyWith(
                  color: AyarTheme.gold,
                  letterSpacing: 1.8,
                ),
              ),
              Text(
                _subtitleForStage(stage),
                style: AyarTheme.title.copyWith(fontSize: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _titleForStage(KycStage stage) {
    switch (stage) {
      case KycStage.emailVerification:
        return 'OTP';
      case KycStage.tier1Verified:
        return 'TIER 1';
      case KycStage.uploadCivilId:
        return 'UPLOAD';
      case KycStage.verifyMobileId:
        return 'VERIFY';
      case KycStage.tier2Verified:
        return 'TIER 2';
    }
  }

  String _subtitleForStage(KycStage stage) {
    switch (stage) {
      case KycStage.emailVerification:
        return 'VERIFIED';
      case KycStage.tier1Verified:
        return 'VERIFIED';
      case KycStage.uploadCivilId:
        return 'CIVIL ID';
      case KycStage.verifyMobileId:
        return 'MOBILE ID';
      case KycStage.tier2Verified:
        return 'VERIFIED';
    }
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

class _KycStageContent extends ConsumerWidget {
  const _KycStageContent({
    required this.kycState,
    required this.phoneController,
    required this.emailController,
    required this.civilIdNumberController,
    required this.onSendEmailOtp,
    required this.onVerifyEmail,
  });

  final KycState kycState;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController civilIdNumberController;
  final Future<void> Function() onSendEmailOtp;
  final VoidCallback onVerifyEmail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (kycState.stage) {
      case KycStage.emailVerification:
        return _EmailVerificationSection(
          phoneController: phoneController,
          emailController: emailController,
          kycState: kycState,
          onSendEmailOtp: onSendEmailOtp,
          onVerifyEmail: onVerifyEmail,
        );
      case KycStage.tier1Verified:
        return _Tier1VerifiedSection(
          phoneController: phoneController,
          emailController: emailController,
          kycState: kycState,
        );
      case KycStage.uploadCivilId:
        return _UploadCivilIdSection(
          phoneController: phoneController,
          kycState: kycState,
        );
      case KycStage.verifyMobileId:
        return _VerifyMobileIdSection(
          kycState: kycState,
          civilIdNumberController: civilIdNumberController,
        );
      case KycStage.tier2Verified:
        return _Tier2VerifiedSection(
          phoneController: phoneController,
          kycState: kycState,
        );
    }
  }
}

class _EmailVerificationSection extends StatelessWidget {
  const _EmailVerificationSection({
    required this.phoneController,
    required this.emailController,
    required this.kycState,
    required this.onSendEmailOtp,
    required this.onVerifyEmail,
  });

  final TextEditingController phoneController;
  final TextEditingController emailController;
  final KycState kycState;
  final Future<void> Function() onSendEmailOtp;
  final VoidCallback onVerifyEmail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyarTextField(
          controller: phoneController,
          enabled: false,
          prefix: const CountrySelector(enableSelection: false),
          suffix: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AyarTheme.success.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '✔',
              style: AyarTheme.body.copyWith(color: AyarTheme.success),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Icon(Icons.mail_rounded, color: AyarTheme.gold, size: 32),
        const SizedBox(height: 12),
        AyarTextField(
          controller: emailController,
          hintText: 'Enter Email',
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
                    : Text(
                      'Send OTP',
                      style: AyarTheme.body.copyWith(color: AyarTheme.gold),
                    ),
          ),
        ),
        const SizedBox(height: 24),
        AyarButton(
          label: 'Verify',
          onPressed: kycState.isValidEmail ? onVerifyEmail : null,
        ),
      ],
    );
  }
}

class _Tier1VerifiedSection extends ConsumerWidget {
  const _Tier1VerifiedSection({
    required this.phoneController,
    required this.emailController,
    required this.kycState,
  });

  final TextEditingController phoneController;
  final TextEditingController emailController;
  final KycState kycState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyarTextField(
          controller: phoneController,
          enabled: false,
          prefix: const CountrySelector(enableSelection: false),
        ),
        const SizedBox(height: 16),
        AyarTextField(
          controller: emailController,
          enabled: false,
          prefix: const Icon(Icons.mail_rounded, color: AyarTheme.gold),
        ),
        const SizedBox(height: 24),
        AyarButton(
          label: 'Proceed to Tier 2 Verification',
          onPressed: () {
            ref.read(kycControllerProvider.notifier).proceedToTier2();
          },
        ),
      ],
    );
  }
}

class _UploadCivilIdSection extends ConsumerWidget {
  const _UploadCivilIdSection({
    required this.phoneController,
    required this.kycState,
  });

  final TextEditingController phoneController;
  final KycState kycState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycControllerProvider.notifier);
    final civilIdLabel =
        kycState.civilIdFileName?.isNotEmpty == true
            ? kycState.civilIdFileName!
            : 'Upload Civil ID';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyarTextField(
          controller: phoneController,
          enabled: false,
          prefix: const CountrySelector(enableSelection: false),
        ),
        const SizedBox(height: 24),
        Icon(Icons.upload_file_rounded, color: AyarTheme.gold, size: 40),
        const SizedBox(height: 16),
        AyarButton(
          label: civilIdLabel,
          onPressed: () {
            // Placeholder: simulate a successful upload. Replace with
            // real file picker / upload integration as needed.
            notifier.setCivilIdFileName('Screenshot123.png');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Civil ID uploaded'),
                backgroundColor: AyarTheme.surface,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        AyarButton(
          label: 'Proceed',
          onPressed:
              kycState.canProceedFromCivilId
                  ? notifier.proceedFromCivilId
                  : null,
        ),
      ],
    );
  }
}

class _VerifyMobileIdSection extends ConsumerWidget {
  const _VerifyMobileIdSection({
    required this.kycState,
    required this.civilIdNumberController,
  });

  final KycState kycState;
  final TextEditingController civilIdNumberController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycControllerProvider.notifier);
    if (civilIdNumberController.text != kycState.civilIdNumber) {
      civilIdNumberController.text = kycState.civilIdNumber;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user_rounded, color: AyarTheme.gold, size: 32),
            const SizedBox(width: 16),
            Icon(Icons.badge_rounded, color: AyarTheme.gold, size: 32),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Verify Mobile ID - Enter Civil ID Number',
          textAlign: TextAlign.center,
          style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
        ),
        const SizedBox(height: 16),
        AyarTextField(
          controller: civilIdNumberController,
          hintText: '1234567890123',
          keyboardType: TextInputType.number,
          onChanged: notifier.updateCivilIdNumber,
        ),
        const SizedBox(height: 24),
        AyarButton(
          label: 'Proceed',
          onPressed:
              kycState.hasCivilIdNumber
                  ? () => notifier.requestMobileVerification()
                  : null,
          loading: kycState.requestingMobileVerification,
        ),
        const SizedBox(height: 24),
        if (kycState.requestingMobileVerification)
          Text(
            'A request has been initiated & sent to Kuwait Mobile ID.\nPlease approve the request.',
            textAlign: TextAlign.center,
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
          ),
      ],
    );
  }
}

class _Tier2VerifiedSection extends ConsumerWidget {
  const _Tier2VerifiedSection({
    required this.phoneController,
    required this.kycState,
  });

  final TextEditingController phoneController;
  final KycState kycState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.read(appSessionControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyarTextField(
          controller: phoneController,
          enabled: false,
          prefix: const CountrySelector(enableSelection: false),
        ),
        const SizedBox(height: 18),
        Icon(Icons.upload_file_rounded, color: AyarTheme.gold, size: 32),
        const SizedBox(height: 8),
        AyarTextField(
          controller: TextEditingController(
            text: kycState.civilIdFileName ?? 'Screenshot123.png',
          ),
          enabled: false,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user_rounded, color: AyarTheme.gold, size: 32),
            const SizedBox(width: 16),
            Icon(Icons.badge_rounded, color: AyarTheme.gold, size: 32),
          ],
        ),
        const SizedBox(height: 16),
        AyarTextField(
          controller: TextEditingController(
            text:
                kycState.mobileIdNumber.isNotEmpty
                    ? kycState.mobileIdNumber
                    : '1234567891234',
          ),
          enabled: false,
        ),
        const SizedBox(height: 24),
        AyarButton(
          label: 'Request Tier 3 Verification',
          onPressed: () async {
            ref.read(kycControllerProvider.notifier).reset();
            await session.markLoggedIn();
            if (context.mounted) {
              Navigator.of(context).pushReplacementNamed(AppRouter.main);
            }
          },
        ),
      ],
    );
  }
}
