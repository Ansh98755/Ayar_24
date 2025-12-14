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
import 'package:ayar_app/widgets/star_pattern_background.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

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
    final sessionLoading =
        session.isLoading && session.valueOrNull == null;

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
        icon: Icons.verified_user_outlined,
        onRefresh: _refreshStatus,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (statusState.requiresAuth || !loggedIn) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        icon: Icons.verified_user_outlined,
        onRefresh: _refreshStatus,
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
        icon: Icons.verified_user_outlined,
        onRefresh: _refreshStatus,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (statusState.error != null && status == null) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        icon: Icons.verified_user_outlined,
        onRefresh: _refreshStatus,
        child: _ErrorCard(message: statusState.error!, onRetry: _refreshStatus),
      );
    }

    if (status == null) {
      return ProfileSectionScaffold(
        title: 'Verification Status',
        icon: Icons.verified_user_outlined,
        onRefresh: _refreshStatus,
        child: _ErrorCard(
          message: 'Verification status unavailable',
          onRetry: _refreshStatus,
        ),
      );
    }

    final nationality = _resolveNationality(infoState, countryState);
    final phoneDisplay = rawPhone.isNotEmpty ? rawPhone : 'Not provided yet';
    final emailDisplay =
        infoState.info?.email?.isNotEmpty == true
            ? infoState.info!.email!
            : 'Not provided yet';
    final civilIdDisplay =
        status.civilId?.isNotEmpty == true ? status.civilId! : 'Not provided';
    final civilIdFileDisplay =
        status.civilIdFileName?.isNotEmpty == true
            ? status.civilIdFileName!
            : 'No document uploaded';
    final tier3Display =
        status.tier3Approved
            ? 'Approved'
            : status.tier3Requested
            ? 'Requested'
            : 'Not requested';

    return ProfileSectionScaffold(
      title: 'Verification Status',
      icon: Icons.verified_user_outlined,
      onRefresh: _refreshStatus,
      actions: [
        IconButton(
          onPressed: () => _refreshStatus(),
          icon: const Icon(Icons.refresh, color: Colors.white),
          tooltip: 'Refresh status',
        ),
      ],
      child: RefreshIndicator(
        onRefresh: _refreshStatus,
        color: AyarTheme.gold,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: StarPatternBackground(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _TierBadge(status: status),
                  const SizedBox(height: 24),
                  _VerificationDetail(
                    icon: Icons.flag,
                    label: 'Nationality',
                    value: nationality,
                  ),
                  const SizedBox(height: 16),
                  _VerificationDetail(
                    icon: Icons.phone_android,
                    label: 'Phone',
                    value: phoneDisplay,
                  ),
                  const SizedBox(height: 16),
                  _VerificationDetail(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: emailDisplay,
                  ),
                  const SizedBox(height: 16),
                  _VerificationDetail(
                    icon: Icons.badge_outlined,
                    label: 'Civil ID',
                    value: civilIdDisplay,
                  ),
                  const SizedBox(height: 16),
                  _VerificationDetail(
                    icon: Icons.insert_drive_file_outlined,
                    label: 'Civil ID File',
                    value: civilIdFileDisplay,
                  ),
                  const SizedBox(height: 16),
                  _VerificationDetail(
                    icon: Icons.verified_outlined,
                    label: 'Tier 2 Status',
                    value: status.tier2Verified ? 'Verified' : 'Pending',
                  ),
                  const SizedBox(height: 16),
                  _VerificationDetail(
                    icon: Icons.workspace_premium_outlined,
                    label: 'Tier 3 Status',
                    value: tier3Display,
                  ),
                  const SizedBox(height: 28),
                  AyarButton(
                    label: _tierCtaLabel(status),
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRouter.kyc,
                        arguments: KycArguments(phoneNumber: phoneForKyc),
                      );
                    },
                    loading: statusState.loading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _resolveNationality(
  CustomerInfoState infoState,
  CountryState countryState,
) {
  final countryId = infoState.info?.countryId;
  if (countryId != null) {
    for (final country in countryState.countries) {
      if (country.id == countryId) {
        return country.name;
      }
    }
  }
  return countryState.selected.name;
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Sign in to view your verification status.',
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          AyarButton(label: 'Login', onPressed: onLogin),
        ],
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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: AyarTheme.danger.withOpacity(0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          AyarButton(label: 'Retry', onPressed: onRetry, expanded: false),
        ],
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        gradient: const LinearGradient(
          colors: [Color(0xFF3A3630), Color(0xFF1F1E1E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_moon_outlined, size: 48, color: AyarTheme.gold),
          const SizedBox(height: 16),
          Text(_tierLabel, style: AyarTheme.title.copyWith(letterSpacing: 2)),
          const SizedBox(height: 6),
          Text(
            _tierSubtitle,
            style: AyarTheme.body.copyWith(
              color: AyarTheme.gold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationDetail extends StatelessWidget {
  const _VerificationDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.black.withOpacity(0.25),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.05),
            ),
            child: Icon(icon, color: AyarTheme.gold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AyarTheme.hint),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AyarTheme.gold),
        ],
      ),
    );
  }
}
