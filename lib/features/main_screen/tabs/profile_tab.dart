import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/auth/repository/auth_repository.dart';
import 'package:ayar_app/features/device/service/device_info_service.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/main_screen/controller/main_navigation_controller.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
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
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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

  Future<void> _openLoginSheet(BuildContext context) async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (!mounted || result == null) return;
    if (result.kycRequired) {
      Navigator.of(context).pushNamed(
        AppRouter.kyc,
        arguments: KycArguments(phoneNumber: result.phoneNumber),
      );
    }
    await ref.read(customerInfoControllerProvider.notifier).load(force: true);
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
      final loggedInChanged = prevLogged != nextLogged;

      if (nextLogged && nextHasToken && (tokenChanged || loggedInChanged)) {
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
          onCartTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
          onGoldTap: () => GoldGptBottomSheet.show(context),
        ),
        Expanded(
          child: CustomScrollView(
            key: const PageStorageKey('profile-tab'),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16.w, // left padding
                  16.h, // top padding
                  16.w, // right padding
                  0, // bottom padding removed to avoid double spacing
                ),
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
                padding: EdgeInsets.fromLTRB(
                  16.w, // left padding
                  16.h, // top padding
                  16.w, // right padding
                  16.h, // bottom padding
                ),
                sliver: SliverToBoxAdapter(
                  child: _ProfileMenuGrid(items: primaryItems),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  0,
                  16.w,
                  80.h,
                ),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.all(
                      AyarSpacing.md.w,
                    ), // Responsive padding
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(AyarRadii.lg),
                    ),
                    child: Column(
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final double spacing =
                                AyarSpacing.md.w; // Responsive spacing
                            final double tileHeight =
                                80.h; // Responsive tile height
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
                          SizedBox(
                            height: AyarSpacing.md.h,
                          ), // Responsive spacing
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
      padding: EdgeInsets.all(16.w), // Responsive padding
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24.r), // Responsive radius
      ),
      child: Row(
        children: [
          AyarShimmer.box(
            height: 64.h, // Responsive height
            width: 64.w, // Responsive width
            radius: BorderRadius.circular(32.r), // Responsive radius
          ),
          SizedBox(width: 16.w), // Responsive spacing
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AyarShimmer.box(
                  height: 20.h, // Responsive height
                  width: 180.w, // Responsive width
                  radius: BorderRadius.circular(8.r), // Responsive radius
                ),
                SizedBox(height: 12.h), // Responsive spacing
                AyarShimmer.box(
                  height: 16.h, // Responsive height
                  width: 140.w, // Responsive width
                  radius: BorderRadius.circular(8.r), // Responsive radius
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
      padding: EdgeInsets.all(16.w), // Responsive padding
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24.r), // Responsive radius
        border: Border.all(color: AyarTheme.danger.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: AyarTheme.danger,
            size: 24.w,
          ), // Max 24px icon
          SizedBox(width: 12.w), // Responsive spacing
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
      padding: EdgeInsets.all(16.w), // Responsive padding
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24.r), // Responsive radius
        border: Border.all(color: AyarTheme.outline.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sign in to view your profile',
            style: AyarTheme.title.copyWith(
              fontSize: 20.sp,
            ), // Increased from 18.sp
          ),

          SizedBox(height: 14.h), // Responsive spacing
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
    final double spacing = AyarSpacing.md.w; // Responsive spacing
    final double tileHeight = 100.h; // Slightly reduced tile height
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
                  borderRadius: BorderRadius.circular(AyarRadii.md),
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
                  borderRadius: BorderRadius.circular(AyarRadii.md),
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

  // Call LogOut API with device ID (same as registration/startup)
  try {
    final deviceInfo = await ref.read(deviceInfoServiceProvider).getDeviceInfo();
    await ref.read(authRepositoryProvider).logOut(deviceInfo.deviceId);
  } catch (_) {
    // Proceed with local logout regardless of API result
  }

  final router = ref.read(appRouterProvider);
  ref.read(authFlowControllerProvider.notifier).reset();
  ref.read(kycControllerProvider.notifier).reset();
  await ref.read(appSessionControllerProvider.notifier).logout();

  // Reset navigation to home tab (index 0)
  ref.read(mainNavigationControllerProvider.notifier).setIndex(0);

  router.navigatorKey.currentState?.pushNamedAndRemoveUntil(
    AppRouter.main,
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ), // Responsive radius
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            24.h,
            20.w,
            16.h,
          ), // Responsive padding
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.w, // Responsive width
                height: 56.h, // Responsive height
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
                    width: 24.w, // Max 24px icon
                    height: 24.h, // Max 24px icon
                    errorBuilder: (_, __, ___) {
                      return Icon(
                        Icons.logout_rounded,
                        color: const Color(0xFFE05B4C),
                        size: 24.w, // Max 24px icon
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 16.h), // Responsive spacing
              Text(
                'Are you sure,',
                style: AyarTheme.body.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 28.sp,
                ),
              ),
              SizedBox(height: 4.h), // Responsive spacing
              Text(
                'You want to Logout?',
                style: AyarTheme.body.copyWith(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 24.sp, // Increased font size
                ),
              ),
              SizedBox(height: 20.h), // Responsive spacing
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF8E68A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            12.r,
                          ), // Responsive radius
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: 12.h,
                        ), // Responsive padding
                      ),
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(
                        'No',
                        style: AyarTheme.body.copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.w700,
                          fontSize: 24.sp, // Increased font size
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w), // Responsive spacing
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: const BorderSide(color: Color(0xFFE05B4C)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            12.r,
                          ), // Responsive radius
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: 12.h,
                        ), // Responsive padding
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(
                        'Yes',
                        style: AyarTheme.body.copyWith(
                          color: const Color(0xFFE05B4C),
                          fontWeight: FontWeight.w700,
                          fontSize: 24.sp, // Increased font size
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
          color: const Color(0xFF3F3F3F),
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 20.r, // Responsive blur radius
              offset: Offset(0, 12.h), // Responsive offset
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AyarRadii.md),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24.w, // left padding
              18.h, // top padding
              16.w, // right padding
              14.h, // bottom padding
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
                      width: 24.w, // Max 24px icon container
                      height: 24.h, // Max 24px icon container
                      child:
                          data.assetPath != null
                              ? Image.asset(
                                data.assetPath!,
                                fit: BoxFit.contain,
                                width: 24.w, // Max 24px icon
                                height: 24.h, // Max 24px icon
                                errorBuilder: (_, __, ___) {
                                  return Icon(
                                    Icons.image_not_supported_outlined,
                                    color: Colors.white54,
                                    size: 24.w, // Max 24px icon
                                  );
                                },
                              )
                              : Icon(
                                Icons.image_outlined,
                                color: Colors.white70,
                                size: 24.w, // Max 24px icon
                              ),
                    ),
                    SvgPicture.asset(
                      'assets/icons/profile_cards_icon.svg',
                      width: 10.w,
                      height: 20.h,
                    ),
                  ],
                ),
                if (height <= 80.h)
                  SizedBox(height: 2.h)
                else
                  const Spacer(), // Responsive spacing
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    context.tr(data.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AyarTheme.body.copyWith(
                      fontSize:
                          20.sp, // Increased from 18.sp for better readability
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
          color: const Color(0xFF3F3F3F),
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 20.r, // Responsive blur radius
              offset: Offset(0, 12.h), // Responsive offset
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AyarRadii.md),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12.w, // Responsive padding
              vertical: 10.h, // Responsive padding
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
                      width: 24.w, // Max 24px icon container
                      height: 24.h, // Max 24px icon container
                      child:
                          data.assetPath != null
                              ? Image.asset(
                                data.assetPath!,
                                fit: BoxFit.contain,
                                width: 24.w, // Max 24px icon
                                height: 24.h, // Max 24px icon
                                errorBuilder: (_, __, ___) {
                                  return Icon(
                                    Icons.image_not_supported_outlined,
                                    color: Colors.white54,
                                    size: 24.w, // Max 24px icon
                                  );
                                },
                              )
                              : Icon(
                                Icons.image_outlined,
                                color: Colors.white70,
                                size: 24.w, // Max 24px icon
                              ),
                    ),
                    SvgPicture.asset(
                      'assets/icons/profile_cards_icon.svg',
                      width: 16.w,
                      height: 16.h,
                    ),
                  ],
                ),
                SizedBox(height: 10.h), // Responsive spacing
                Flexible(
                  child: Text(
                    context.tr(data.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AyarTheme.body.copyWith(
                      fontSize:
                          20.sp, // Increased from 18.sp for better readability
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
        padding: EdgeInsets.symmetric(
          vertical: 12.h,
          horizontal: 16.w,
        ), // Responsive padding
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
              width: 20.w, // Responsive icon size
              height: 20.h, // Responsive icon size
              errorBuilder: (_, __, ___) {
                return Icon(
                  Icons.logout_rounded,
                  color: const Color(0xFFE05B4C),
                  size: 20.w, // Responsive icon size
                );
              },
            ),
            SizedBox(width: 8.w), // Responsive spacing
            Text(
              context.tr('Log Out'),
              style: AyarTheme.body.copyWith(
                color: const Color(0xFFE05B4C),
                fontWeight: FontWeight.w800,
                fontSize: 18.sp, // Increased from 15.sp for better readability
              ),
            ),
          ],
        ),
      ),
    );
  }
}
