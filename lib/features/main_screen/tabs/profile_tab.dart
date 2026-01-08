import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/features/profile/controller/customer_info_controller.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:ayar_app/features/profile/view/screens/screens.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/profile_header_card.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCustomerInfo());
  }

  void _loadCustomerInfo({bool force = false}) {
    ref.read(customerInfoControllerProvider.notifier).load(force: force);
  }

  Future<void> _openLoginSheet(BuildContext context) {
    final router = ref.read(appRouterProvider);
    return router.openLoginSheet(context: context);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AppSessionState>>(appSessionControllerProvider, (
      previous,
      next,
    ) {
      final prevLogged = previous?.valueOrNull?.loggedIn ?? false;
      final prevToken = previous?.valueOrNull?.authToken;
      final nextLogged = next.valueOrNull?.loggedIn ?? false;
      final nextToken = next.valueOrNull?.authToken;
      final nextHasToken = nextToken?.isNotEmpty ?? false;
      final tokenChanged = prevToken != nextToken;

      if (nextLogged && nextHasToken && tokenChanged) {
        _loadCustomerInfo(force: true);
      } else if (!nextLogged && prevLogged) {
        _loadCustomerInfo(force: true);
      }
    });
    final session = ref.watch(appSessionControllerProvider);
    final infoState = ref.watch(customerInfoControllerProvider);
    final isLoggedIn = session.valueOrNull?.loggedIn ?? false;
    final hasToken = session.valueOrNull?.authToken?.isNotEmpty ?? false;
    const iconBase = 'assets/icons/profile';
    final primaryItems = [
      _MenuData(
        'My Profile',
        _builders.myProfile,
        assetPath: '$iconBase/my_profile.png',
      ),
      _MenuData(
        'Order History',
        _builders.orderHistory,
        assetPath: '$iconBase/order_history.png',
      ),
      _MenuData(
        'Verification Status',
        _builders.verificationStatus,
        assetPath: 'assets/icons/verification_status.png',
      ),
      _MenuData(
        'My Bank Accounts',
        _builders.bankAccounts,
        assetPath: '$iconBase/mybank_accounts.png',
      ),
      _MenuData(
        'Addresses',
        _builders.addresses,
        assetPath: '$iconBase/addresses.png',
      ),
      _MenuData(
        'Delivery Delegates',
        _builders.deliveryDelegates,
        assetPath: '$iconBase/delivery_delegate.png',
      ),
      _MenuData(
        'Ayar24 Accounts',
        _builders.ayar24Accounts,
        assetPath: '$iconBase/Ayar24accounts.png',
      ),
      _MenuData(
        'Price Calculator',
        _builders.priceCalculator,
        assetPath: '$iconBase/price+calculator.png',
      ),
      _MenuData(
        'About Us',
        _builders.aboutUs,
        assetPath: '$iconBase/about_us.png',
      ),
      _MenuData('FAQs', _builders.faqs, assetPath: '$iconBase/FAQ.png'),
      _MenuData(
        'Terms & Conditions',
        _builders.terms,
        assetPath: '$iconBase/termsconditions.png',
      ),
      _MenuData(
        'Privacy Policy',
        _builders.privacy,
        assetPath: '$iconBase/privacy_policy.png',
      ),
    ];
    final trailingItems = [
      _MenuData(
        'Language',
        _builders.language,
        assetPath: '$iconBase/switch_language.png',
      ),
      _MenuData(
        'Security',
        _builders.security,
        assetPath: '$iconBase/security.png',
      ),
      _MenuData(
        'Devices',
        _builders.devices,
        assetPath: 'assets/icons/devices.png',
      ),
    ];

    return Column(
      children: [
        MainScreenAppBar(
          onRefresh: () => _loadCustomerInfo(force: true),
          onBellTap: () => NotificationLauncher.open(context),
          onGoldTap: () => GoldGptBottomSheet.show(context),
        ),
        Expanded(
          child: CustomScrollView(
            key: const PageStorageKey('profile-tab'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                sliver: SliverToBoxAdapter(
                  child: _ProfileInfoHeader(
                    state: infoState,
                    isLoggedIn: isLoggedIn,
                    hasToken: hasToken,
                    onRetry: () => _loadCustomerInfo(force: true),
                    onLogin: () => _openLoginSheet(context),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(6, AyarSpacing.md, 6, 0),
                sliver: SliverToBoxAdapter(
                  child: _ProfileMenuGrid(items: primaryItems),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(6, AyarSpacing.md, 6, 80),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(AyarSpacing.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(AyarRadii.lg),
                    ),
                    child: Column(
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final double spacing = AyarSpacing.md.toDouble();
                            final double tileHeight = 80;
                            final double availableWidth = constraints.maxWidth;
                            final double itemWidth =
                                (availableWidth -
                                    (trailingItems.length - 1) * spacing) /
                                trailingItems.length;
                            return Row(
                              children: [
                                for (
                                  int i = 0;
                                  i < trailingItems.length;
                                  i++
                                ) ...[
                                  _TrailingMenuTile(
                                    data: trailingItems[i],
                                    width: itemWidth,
                                    height: tileHeight,
                                    onTap:
                                        () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: trailingItems[i].builder,
                                          ),
                                        ),
                                  ),
                                  if (i + 1 < trailingItems.length)
                                    SizedBox(width: spacing),
                                ],
                              ],
                            );
                          },
                        ),
                        if (isLoggedIn && hasToken) ...[
                          const SizedBox(height: AyarSpacing.md),
                          _LogoutBar(onTap: () => _handleLogout(context, ref)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileInfoHeader extends StatelessWidget {
  const _ProfileInfoHeader({
    required this.state,
    required this.isLoggedIn,
    required this.hasToken,
    required this.onRetry,
    required this.onLogin,
  });

  final CustomerInfoState state;
  final bool isLoggedIn;
  final bool hasToken;
  final VoidCallback onRetry;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    if (state.loading && state.info == null) {
      return const _ProfileHeaderLoading();
    }
    // Only show login prompt if user is actually not logged in
    // Don't rely solely on requiresAuth as it might be true even when logged in
    if (!isLoggedIn || !hasToken) {
      return _ProfileLoginPrompt(onLogin: onLogin);
    }
    if (state.error != null && state.info == null) {
      return _ProfileErrorCard(message: state.error!, onRetry: onRetry);
    }

    final CustomerInfo? info = state.info;
    if (info != null) {
      return ProfileHeaderCard(
        name: info.fullName,
        subtitle: info.verificationLabel,
        badges: const [], // Removed phone number and email badges
        avatarUrl: info.pictureUrl,
        tier1Verified: info.tier1Verified,
        tier2Verified: info.tier2Verified,
        tier3Approved: info.tier3Approved,
      );
    }

    if (state.loading) return const _ProfileHeaderLoading();
    return _ProfileErrorCard(
      message: state.error ?? 'Profile info unavailable',
      onRetry: onRetry,
    );
  }

}

class _ProfileHeaderLoading extends StatelessWidget {
  const _ProfileHeaderLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          AyarShimmer.box(
            height: 64,
            width: 64,
            radius: BorderRadius.circular(32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AyarShimmer.box(
                  height: 20,
                  width: 180,
                  radius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 12),
                AyarShimmer.box(
                  height: 16,
                  width: 140,
                  radius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileErrorCard extends StatelessWidget {
  const _ProfileErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AyarTheme.danger.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: AyarTheme.danger),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _ProfileLoginPrompt extends StatelessWidget {
  const _ProfileLoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AyarTheme.outline.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sign in to view your profile',
            style: AyarTheme.title.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Log in to sync your Ayar profile details, verification status, and contact info.',
            style: AyarTheme.body,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              AyarButton(label: 'Sign in', expanded: false, onPressed: onLogin),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuData {
  const _MenuData(this.title, this.builder, {this.assetPath});

  final String title;
  final WidgetBuilder builder;
  final String? assetPath;
}

const _ProfileScreenBuilders _builders = _ProfileScreenBuilders();

class _ProfileScreenBuilders {
  const _ProfileScreenBuilders();

  Widget myProfile(BuildContext context) => const MyProfileScreen();
  Widget orderHistory(BuildContext context) => const OrderHistoryScreen();
  Widget verificationStatus(BuildContext context) =>
      const VerificationStatusScreen();
  Widget bankAccounts(BuildContext context) => const BankAccountsScreen();
  Widget addresses(BuildContext context) => const AddressesScreen();
  Widget deliveryDelegates(BuildContext context) =>
      const DeliveryDelegatesScreen();
  Widget ayar24Accounts(BuildContext context) => const Ayar24AccountsScreen();
  Widget priceCalculator(BuildContext context) => const PriceCalculatorScreen();
  Widget aboutUs(BuildContext context) => const AboutUsScreen();
  Widget faqs(BuildContext context) => const FaqScreen();
  Widget terms(BuildContext context) => const TermsScreen();
  Widget privacy(BuildContext context) => const PrivacyPolicyScreen();
  Widget language(BuildContext context) => const LanguageScreen();
  Widget security(BuildContext context) => const SecurityScreen();
  Widget devices(BuildContext context) => const DevicesScreen();
}

class _ProfileMenuGrid extends StatelessWidget {
  const _ProfileMenuGrid({required this.items});

  final List<_MenuData> items;

  @override
  Widget build(BuildContext context) {
    final double spacing = AyarSpacing.md.toDouble();
    final double tileHeight = 112;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Card width inside container (accounting for container padding)
        final double containerCardWidth =
            (constraints.maxWidth - spacing - spacing * 2) / 2;

        final List<_MenuData> allPrimaryItems = items;

        // Split into first 6 items (to be wrapped in black container) and remaining items (Ayar24 Accounts to Privacy Policy)
        final int firstSixCount = 6;
        final List<_MenuData> firstSixItems =
            allPrimaryItems.take(firstSixCount).toList();
        final List<_MenuData> secondContainerItems =
            allPrimaryItems.skip(firstSixCount).toList();

        return Column(
          children: [
            // First 6 items wrapped in deep black container
            if (firstSixItems.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(spacing),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(AyarRadii.lg),
                ),
                child: Column(
                  children: [
                    for (int row = 0; row < firstSixItems.length; row += 2) ...[
                      Row(
                        children: [
                          _ProfileMenuTile(
                            data: firstSixItems[row],
                            width: containerCardWidth,
                            height: tileHeight,
                            onTap:
                                () => _openSection(context, firstSixItems[row]),
                          ),
                          SizedBox(width: spacing),
                          if (row + 1 < firstSixItems.length)
                            _ProfileMenuTile(
                              data: firstSixItems[row + 1],
                              width: containerCardWidth,
                              height: tileHeight,
                              onTap:
                                  () => _openSection(
                                    context,
                                    firstSixItems[row + 1],
                                  ),
                            )
                          else
                            SizedBox(
                              width: containerCardWidth,
                              height: tileHeight,
                            ),
                        ],
                      ),
                      if (row + 2 < firstSixItems.length)
                        SizedBox(height: spacing),
                    ],
                  ],
                ),
              ),
            ],
            // Second container: Ayar24 Accounts to Privacy Policy
            if (secondContainerItems.isNotEmpty && firstSixItems.isNotEmpty)
              SizedBox(height: spacing),
            if (secondContainerItems.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(spacing),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(AyarRadii.lg),
                ),
                child: Column(
                  children: [
                    for (
                      int row = 0;
                      row < secondContainerItems.length;
                      row += 2
                    ) ...[
                      Row(
                        children: [
                          _ProfileMenuTile(
                            data: secondContainerItems[row],
                            width: containerCardWidth,
                            height: tileHeight,
                            onTap:
                                () => _openSection(
                                  context,
                                  secondContainerItems[row],
                                ),
                          ),
                          SizedBox(width: spacing),
                          if (row + 1 < secondContainerItems.length)
                            _ProfileMenuTile(
                              data: secondContainerItems[row + 1],
                              width: containerCardWidth,
                              height: tileHeight,
                              onTap:
                                  () => _openSection(
                                    context,
                                    secondContainerItems[row + 1],
                                  ),
                            )
                          else
                            SizedBox(
                              width: containerCardWidth,
                              height: tileHeight,
                            ),
                        ],
                      ),
                      if (row + 2 < secondContainerItems.length)
                        SizedBox(height: spacing),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _openSection(BuildContext context, _MenuData data) {
    Navigator.of(context).push(MaterialPageRoute(builder: data.builder));
  }
}

Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
  final confirm = await _showLogoutDialog(context);
  if (confirm != true) return;

  final router = ref.read(appRouterProvider);
  ref.read(authFlowControllerProvider.notifier).reset();
  ref.read(kycControllerProvider.notifier).reset();
  await ref.read(appSessionControllerProvider.notifier).logout();

  router.navigatorKey.currentState?.pushNamedAndRemoveUntil(
    AppRouter.language,
    (route) => false,
  );
}

Future<bool?> _showLogoutDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return Dialog(
        backgroundColor: const Color(0xFF3A3A3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [const Color(0xFFEDEDED), const Color(0xFFCFCFCF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/logout_icon.png',
                    width: 30,
                    height: 30,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFE05B4C),
                        size: 30,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure,',
                style: AyarTheme.body.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'You want to Logout?',
                style: AyarTheme.body.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF8E68A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(
                        'No',
                        style: AyarTheme.body.copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: const BorderSide(color: Color(0xFFE05B4C)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(
                        'Yes',
                        style: AyarTheme.body.copyWith(
                          color: const Color(0xFFE05B4C),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.data,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final _MenuData data;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(AyarRadii.lg),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AyarRadii.lg),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AyarSpacing.sm,
              vertical: height <= 80 ? 5.0 : AyarSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child:
                          data.assetPath != null
                              ? Image.asset(
                                  data.assetPath!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) {
                                    return const Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Colors.white54,
                                      size: 24,
                                    );
                                  },
                                )
                              : const Icon(
                                Icons.image_outlined,
                                color: Colors.white70,
                                size: 24,
                              ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ],
                ),
                if (height <= 80) const SizedBox(height: 2) else const Spacer(),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    context.tr(data.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AyarTheme.body.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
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

class _TrailingMenuTile extends StatelessWidget {
  const _TrailingMenuTile({
    required this.data,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final _MenuData data;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(AyarRadii.lg),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AyarRadii.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child:
                          data.assetPath != null
                              ? Image.asset(
                                  data.assetPath!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) {
                                    return const Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Colors.white54,
                                      size: 24,
                                    );
                                  },
                                )
                              : const Icon(
                                Icons.image_outlined,
                                color: Colors.white70,
                                size: 24,
                              ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: Text(
                    context.tr(data.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AyarTheme.body.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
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

class _LogoutBar extends StatelessWidget {
  const _LogoutBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AyarRadii.md),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/logout_icon.png',
              width: 20,
              height: 20,
              errorBuilder: (_, __, ___) {
                return const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFE05B4C),
                  size: 20,
                );
              },
            ),
            const SizedBox(width: 8),
            Text(
              context.tr('Log Out'),
              style: AyarTheme.body.copyWith(
                color: const Color(0xFFE05B4C),
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
