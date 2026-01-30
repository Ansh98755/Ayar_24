import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/controller/customer_info_controller.dart';
import 'package:ayar_app/features/profile/controller/verification_status_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart'
    show AyarButton, AyarButtonVariant;
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    // Always call GetKYCStatus API when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loggedIn =
          ref.read(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
      if (loggedIn) {
        debugPrint(
          '[VerificationStatusScreen] ========== Screen Opened ==========',
        );
        debugPrint(
          '[VerificationStatusScreen] Calling GetKYCStatus API for real-time verification status',
        );
        ref
            .read(verificationStatusControllerProvider.notifier)
            .load(force: true);
      } else {
        debugPrint(
          '[VerificationStatusScreen] Screen opened but user not logged in',
        );
      }
    });
  }

  Future<void> _refreshStatus() async {
    debugPrint(
      '[VerificationStatusScreen] Manual refresh triggered - calling GetKYCStatus API',
    );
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
    if (data.tier3Requested) return 'Requested for Tier3 verification';
    if (data.tier2Verified) return 'Request Tier 3 Verification';
    if (data.tier1Verified) return 'Proceed to Tier 2 Verification';
    return 'Start Verification';
  }

  /// CTA disabled when Tier 3 approved or when Tier 3 already requested (no pending state shown).
  bool _isTierCtaDisabled(KycStatusData data) {
    return data.tier3Approved || data.tier3Requested;
  }

  /// Returns true if the button should use outline variant (for "Request Tier 3 Verification" or "Request for Tier3 verification")
  bool _shouldUseOutlineVariant(KycStatusData data) {
    return (data.tier2Verified || data.tier3Requested) && !data.tier3Approved;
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
    // Prefer email from KYC status API; fallback to customer info
    final emailDisplay =
        (status.email?.trim().isNotEmpty == true
                ? status.email
                : infoState.info?.email?.trim().isNotEmpty == true
                ? infoState.info!.email
                : null)
            ?.trim() ??
        '';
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: availableHeight,
                maxHeight: availableHeight,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Tier Badge with curved gold line
                    Flexible(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _TierBadge(status: status),
                      ),
                    ),
                    // Phone verification: Flag and Yellow Tick in a row
                    Flexible(
                      flex: 2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _FlagIcon(
                                countryIso: countryIso,
                                verified: status.tier1Verified,
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              phoneDisplay,
                              style: AyarTheme.body.copyWith(
                                color: Colors.white,
                                fontSize: 24.sp,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Email verification: Email icon and Yellow Tick in a row
                    Flexible(
                      flex: 2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _EmailIcon(verified: status.tier1Verified),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              emailDisplay,
                              style: AyarTheme.body.copyWith(
                                color: Colors.white,
                                fontSize: 24.sp,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // CTA Button (disabled when Tier 3 approved or Tier 3 already requested)
                    Flexible(
                      flex: 1,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: SizedBox(
                          width: double.infinity,
                          child: AyarButton(
                            label: _tierCtaLabel(status),
                            variant:
                                _shouldUseOutlineVariant(status)
                                    ? AyarButtonVariant.outline
                                    : AyarButtonVariant.solid,
                            onPressed:
                                _isTierCtaDisabled(status)
                                    ? null
                                    : () {
                                      Navigator.of(context).pushNamed(
                                        AppRouter.kyc,
                                        arguments: KycArguments(
                                          phoneNumber: phoneForKyc,
                                        ),
                                      );
                                    },
                            loading: statusState.loading,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              color: AyarTheme.gold.withOpacity(0.8),
              size: 40.w,
            ),
            SizedBox(height: 12.h),
            Text(
              'Sign in to view your verification status.',
              style: AyarTheme.title.copyWith(fontSize: 16.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              'Your verification details will appear here after you log in.',
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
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
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger, size: 40.w),
            SizedBox(height: 12.h),
            Text(
              message,
              style: AyarTheme.body.copyWith(
                color: AyarTheme.textPrimary,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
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
    if (status.tier3Approved) return 'TIER 3';
    if (status.tier2Verified || status.tier3Requested) return 'TIER 2';
    if (status.tier1Verified) return 'TIER 1';
    return 'TIER 0';
  }

  String get _tierSubtitle {
    if (status.tier3Approved) return 'APPROVED';
    if (status.tier2Verified || status.tier3Requested || status.tier1Verified)
      return 'VERIFIED';
    return 'PENDING';
  }

  @override
  Widget build(BuildContext context) {
    final side = 145.w.clamp(145.0, 145.0);
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(side),
            painter: _VerificationRingPainter(status: status),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _tierLabel,
                textAlign: TextAlign.center,
                style: AyarTheme.title.copyWith(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: AyarTheme.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                _tierSubtitle,
                textAlign: TextAlign.center,
                style: AyarTheme.body.copyWith(
                  color: AyarTheme.gold,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Same ring logic as KYC screen: base circle + gold progress arc (equally distributed).
class _VerificationRingPainter extends CustomPainter {
  _VerificationRingPainter({required this.status});

  final KycStatusData status;

  static const int _progressSegments = 4;
  static const double _ringInset = 14;

  static int _progressIndexForStatus(KycStatusData s) {
    if (s.tier3Approved) return _progressSegments;
    if (s.tier2Verified || s.tier3Requested) return 3;
    if (s.tier1Verified) return 2;
    return 1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );
    final rectDeflated = rect.deflate(_ringInset);

    final base =
        Paint()
          ..color = AyarTheme.surface.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
    canvas.drawArc(rectDeflated, 0, 2 * math.pi, false, base);

    final index = _progressIndexForStatus(status);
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
  bool shouldRepaint(covariant _VerificationRingPainter oldDelegate) =>
      oldDelegate.status != status;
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
        // Flag icon, responsive size
        SizedBox(
          width: 48.w,
          height: 48.w,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Image.asset(
              'assets/icons/flag_kuwait.png',
              width: 48.w,
              height: 48.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to emoji if image fails to load
                return Center(
                  child: Text(
                    _isoToFlagEmoji(countryIso),
                    style: TextStyle(fontSize: 32.sp),
                  ),
                );
              },
            ),
          ),
        ),
        if (verified) ...[
          SizedBox(width: 6.w),
          Image.asset(
            'assets/icons/yellow_tick.png',
            width: 20.w,
            height: 20.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.check_circle,
                size: 20.w,
                color: AyarTheme.gold,
              );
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
        Icon(Icons.mail, size: 48.w, color: AyarTheme.gold),
        if (verified) ...[
          SizedBox(width: 6.w),
          Image.asset(
            'assets/icons/yellow_tick.png',
            width: 20.w,
            height: 20.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.check_circle,
                size: 20.w,
                color: AyarTheme.gold,
              );
            },
          ),
        ],
      ],
    );
  }
}
