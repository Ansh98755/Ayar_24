import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/controller/customer_info_controller.dart';
import 'package:ayar_app/features/profile/controller/verification_status_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:math' as math;

class VerificationStatusScreen extends ConsumerStatefulWidget {
  const VerificationStatusScreen({super.key});

  @override
  ConsumerState<VerificationStatusScreen> createState() =>
      _VerificationStatusScreenState();
}

class _VerificationStatusScreenState
    extends ConsumerState<VerificationStatusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loggedIn =
          ref.read(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
      if (loggedIn) {
        ref.read(verificationStatusControllerProvider.notifier).load();
      }
    });
  }

  Future<void> _refreshStatus() async {
    await ref
        .read(verificationStatusControllerProvider.notifier)
        .load(force: true);
  }

  Future<void> _promptLogin(BuildContext context) async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (result == null) return;
    if (result.kycRequired) {
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRouter.kyc,
        arguments: KycArguments(phoneNumber: result.phoneNumber),
      );
      return;
    }
    await ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    await _refreshStatus();
    ref.read(customerInfoControllerProvider.notifier).load(force: true);
  }

  String _normalizePhone(String? value) {
    if (value == null) return '';
    final matches = RegExp(r'\d+').allMatches(value);
    final buffer = StringBuffer();
    for (final match in matches) {
      buffer.write(match.group(0));
    }
    return buffer.toString();
  }

  String _tierCtaLabel(KycStatusData data) {
    if (data.tier3Approved) return 'Tier 3 Approved';
    if (data.tier3Requested) return 'Tier 3 Requested';
    if (data.tier2Verified) return 'Request Tier 3 Verification';
    if (data.tier1Verified) return 'Proceed to Tier 2 Verification';
    return 'Start Verification';
  }

  @override
  Widget build(BuildContext context) {
    final statusState = ref.watch(verificationStatusControllerProvider);
    final session = ref.watch(appSessionControllerProvider);
    final infoState = ref.watch(customerInfoControllerProvider);
    final countryState = ref.watch(countryControllerProvider);
    final sessionLoading = session.isLoading && session.valueOrNull == null;

    ref.listen(verificationStatusControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    final loggedIn = session.valueOrNull?.loggedIn ?? false;
    final status = statusState.status;
    final rawPhone = status?.phone ?? infoState.info?.phone ?? '';
    final normalizedPhone = _normalizePhone(rawPhone);
    final phoneForKyc = normalizedPhone.isNotEmpty ? normalizedPhone : rawPhone;

    if (sessionLoading) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        iconAssetPath: 'assets/icons/verification_status.png',
        onRefresh: _refreshStatus,
        backgroundImagePath: 'assets/onboarding_screen_background.png',
        child: const Center(
          child: CircularProgressIndicator(color: AyarTheme.gold),
        ),
      );
    }

    if (statusState.requiresAuth || !loggedIn) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        iconAssetPath: 'assets/icons/verification_status.png',
        onRefresh: _refreshStatus,
        backgroundImagePath: 'assets/onboarding_screen_background.png',
        actions: [
          IconButton(
            onPressed: () => _promptLogin(context),
            icon: const Icon(Icons.login, color: Colors.white),
            tooltip: 'Login to view status',
          ),
        ],
        child: _LoginPrompt(onLogin: () => _promptLogin(context)),
      );
    }

    if (statusState.loading && status == null) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        iconAssetPath: 'assets/icons/verification_status.png',
        onRefresh: _refreshStatus,
        backgroundImagePath: 'assets/onboarding_screen_background.png',
        child: const Center(
          child: CircularProgressIndicator(color: AyarTheme.gold),
        ),
      );
    }

    if (statusState.error != null && status == null) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        iconAssetPath: 'assets/icons/verification_status.png',
        onRefresh: _refreshStatus,
        backgroundImagePath: 'assets/onboarding_screen_background.png',
        child: _ErrorCard(message: statusState.error!, onRetry: _refreshStatus),
      );
    }

    if (status == null) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        iconAssetPath: 'assets/icons/verification_status.png',
        onRefresh: _refreshStatus,
        backgroundImagePath: 'assets/onboarding_screen_background.png',
        child: _ErrorCard(
          message: 'Verification status unavailable',
          onRetry: _refreshStatus,
        ),
      );
    }

    final phoneDisplay = rawPhone.isNotEmpty ? rawPhone : '+965 12345678';
    final emailDisplay =
        infoState.info?.email?.isNotEmpty == true
            ? infoState.info!.email!
            : '';
    final countryIso = countryState.selected.iso;

    const backgroundPath = 'assets/onboarding_screen_background.png';
    if (kDebugMode) {
      print(
        '[VerificationStatusScreen] Main content state - setting backgroundImagePath: $backgroundPath',
      );
    }

    return ProfileSectionScaffold(
      title: 'Verification Status',
      iconAssetPath: 'assets/icons/verification_status.png',
      onRefresh: _refreshStatus,
      backgroundImagePath: backgroundPath,
      child: RefreshIndicator(
        onRefresh: _refreshStatus,
        color: AyarTheme.gold,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            child: Column(
              children: [
                // Tier Badge with curved gold line
                _TierBadge(status: status),
                const SizedBox(height: 80),
                // Phone verification: Flag and Yellow Tick in a row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Flag icon with verification badge
                    _FlagIcon(
                      countryIso: countryIso,
                      verified: status.tier1Verified,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Phone number text
                Text(
                  phoneDisplay,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 48),
                // Email verification: Email icon and Yellow Tick in a row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Email icon with verification badge
                    _EmailIcon(verified: status.tier1Verified),
                  ],
                ),
                const SizedBox(height: 20),
                // Email text
                Text(
                  emailDisplay,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 80),
                // CTA Button (disabled when already tier 3 approved)
                SizedBox(
                  width: double.infinity,
                  child: AyarButton(
                    label: _tierCtaLabel(status),
                    onPressed: status.tier3Approved
                        ? null
                        : () {
                            Navigator.of(context).pushNamed(
                              AppRouter.kyc,
                              arguments: KycArguments(phoneNumber: phoneForKyc),
                            );
                          },
                    loading: statusState.loading,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              color: AyarTheme.gold.withOpacity(0.8),
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Sign in to view your verification status.',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your verification details will appear here after you log in.',
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AyarButton(label: 'Login', onPressed: onLogin, expanded: false),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AyarButton(label: 'Retry', onPressed: onRetry, expanded: false),
          ],
        ),
      ),
    );
  }
}

class _TierBadge extends StatelessWidget {
  const _TierBadge({required this.status});

  final KycStatusData status;

  String get _tierLabel {
    if (status.tier3Approved || status.tier3Requested) return 'TIER 3';
    if (status.tier2Verified) return 'TIER 2';
    if (status.tier1Verified) return 'TIER 1';
    return 'TIER 0';
  }

  String get _tierSubtitle {
    if (status.tier3Approved) return 'APPROVED';
    if (status.tier3Requested) return 'REQUESTED';
    if (status.tier2Verified || status.tier1Verified) return 'VERIFIED';
    return 'PENDING';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Gold curved line decoration
        SizedBox(
          width: 140,
          height: 50,
          child: CustomPaint(painter: _GoldCurvePainter()),
        ),
        const SizedBox(height: 12),
        Text(
          _tierLabel,
          style: AyarTheme.title.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _tierSubtitle,
          style: AyarTheme.body.copyWith(
            color: AyarTheme.gold,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }
}

class _GoldCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AyarTheme.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;

    final path = Path();
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height + 25),
      width: size.width * 0.9,
      height: size.height * 2.2,
    );
    path.addArc(rect, math.pi + 0.35, math.pi - 0.7);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FlagIcon extends StatelessWidget {
  const _FlagIcon({required this.countryIso, required this.verified});

  final String countryIso;
  final bool verified;

  String _isoToFlagEmoji(String iso) {
    if (iso.length != 2) return '🏳️';
    final upper = iso.toUpperCase();
    final first = upper.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final second = upper.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCodes([first, second]);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Flag icon, match size with email icon (56x56), no container
        SizedBox(
          width: 56,
          height: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/icons/flag_kuwait.png',
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to emoji if image fails to load
                return Center(
                  child: Text(
                    _isoToFlagEmoji(countryIso),
                    style: const TextStyle(fontSize: 40),
                  ),
                );
              },
            ),
          ),
        ),
        if (verified) ...[
          const SizedBox(width: 8),
          Image.asset(
            'assets/icons/yellow_tick.png',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.check_circle, size: 24, color: AyarTheme.gold);
            },
          ),
        ],
      ],
    );
  }
}

class _EmailIcon extends StatelessWidget {
  const _EmailIcon({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.mail, size: 56, color: AyarTheme.gold),
        if (verified) ...[
          const SizedBox(width: 8),
          Image.asset(
            'assets/icons/yellow_tick.png',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.check_circle, size: 24, color: AyarTheme.gold);
            },
          ),
        ],
      ],
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: AyarTheme.gold,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF2A2A2A), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AyarTheme.gold.withOpacity(0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.check, size: 16, color: Colors.black),
    );
  }
}
