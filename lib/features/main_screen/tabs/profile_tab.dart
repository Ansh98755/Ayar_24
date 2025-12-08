import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/features/profile/view/screens/screens.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/profile_header_card.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionControllerProvider);
    final isLoggedIn = session.valueOrNull?.loggedIn ?? false;
    final hasToken = session.valueOrNull?.authToken?.isNotEmpty ?? false;
    final primaryItems = [
      _MenuData(Icons.person_outline, 'My Profile', _builders.myProfile),
      _MenuData(
        Icons.receipt_long_outlined,
        'Order History',
        _builders.orderHistory,
      ),
      _MenuData(
        Icons.verified_user_outlined,
        'Verification Status',
        _builders.verificationStatus,
      ),
      _MenuData(
        Icons.account_balance_outlined,
        'My Bank Accounts',
        _builders.bankAccounts,
      ),
      _MenuData(Icons.location_on_outlined, 'Addresses', _builders.addresses),
      _MenuData(
        Icons.delivery_dining,
        'Delivery Delegates',
        _builders.deliveryDelegates,
      ),
      _MenuData(
        Icons.account_tree_outlined,
        'Ayar24 Accounts',
        _builders.ayar24Accounts,
      ),
      _MenuData(
        Icons.calculate_outlined,
        'Price Calculator',
        _builders.priceCalculator,
      ),
      _MenuData(Icons.info_outline, 'About Us', _builders.aboutUs),
      _MenuData(Icons.question_answer_outlined, 'FAQs', _builders.faqs),
      _MenuData(
        Icons.description_outlined,
        'Terms & Conditions',
        _builders.terms,
      ),
      _MenuData(
        Icons.privacy_tip_outlined,
        'Privacy Policy',
        _builders.privacy,
      ),
    ];
    final trailingItems = [
      _MenuData(Icons.translate, 'Language', _builders.language),
      _MenuData(Icons.lock_outline, 'Security', _builders.security),
      _MenuData(Icons.devices_other, 'Devices', _builders.devices),
    ];

    return CustomScrollView(
      key: const PageStorageKey('profile-tab'),
      slivers: [
        const MainScreenAppBarSliver(),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: ProfileHeaderCard(
              name: 'Nasser Essa Zaid AlAttar',
              subtitle: 'Tier 2 Verified',
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          sliver: SliverToBoxAdapter(
            child: _ProfileMenuGrid(items: primaryItems),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: _TrailingActionsRow(items: trailingItems),
          ),
        ),
        if (isLoggedIn && hasToken)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, AyarSpacing.md, 20, 80),
            sliver: SliverToBoxAdapter(
              child: _LogoutBar(onTap: () => _handleLogout(context, ref)),
            ),
          ),
      ],
    );
  }
}

class _MenuData {
  const _MenuData(this.icon, this.title, this.builder);

  final IconData icon;
  final String title;
  final WidgetBuilder builder;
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
  const _ProfileMenuGrid({required this.items, this.trailingRowCount = 0});

  final List<_MenuData> items;
  final int trailingRowCount;

  @override
  Widget build(BuildContext context) {
    final double spacing = AyarSpacing.md.toDouble();
    final double tileHeight = 112;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth =
            (constraints.maxWidth - spacing) / 2; // 2 columns, 1 gap
        final int trailingCount =
            trailingRowCount > 0 && items.length >= trailingRowCount
                ? trailingRowCount
                : 0;
        final int regularLength = items.length - trailingCount;
        final List<_MenuData> primaryItems = items.take(regularLength).toList();
        final List<_MenuData> trailingItems =
            trailingCount == 0
                ? const <_MenuData>[]
                : items.sublist(regularLength);
        final double trailingWidth =
            trailingItems.isEmpty
                ? 0
                : (constraints.maxWidth -
                        (trailingItems.length - 1) * spacing) /
                    trailingItems.length;

        return Column(
          children: [
            for (int row = 0; row < primaryItems.length; row += 2) ...[
              Row(
                children: [
                  _ProfileMenuTile(
                    data: primaryItems[row],
                    width: cardWidth,
                    height: tileHeight,
                    onTap: () => _openSection(context, primaryItems[row]),
                  ),
                  SizedBox(width: spacing),
                  if (row + 1 < primaryItems.length)
                    _ProfileMenuTile(
                      data: primaryItems[row + 1],
                      width: cardWidth,
                      height: tileHeight,
                      onTap: () => _openSection(context, primaryItems[row + 1]),
                    )
                  else
                    SizedBox(width: cardWidth, height: tileHeight),
                ],
              ),
              if (row + 2 < primaryItems.length) SizedBox(height: spacing),
            ],
            if (trailingItems.isNotEmpty && primaryItems.isNotEmpty)
              SizedBox(height: spacing),
            if (trailingItems.isNotEmpty)
              Row(
                children: [
                  for (int i = 0; i < trailingItems.length; i++) ...[
                    _ProfileMenuTile(
                      data: trailingItems[i],
                      width: trailingWidth,
                      height: tileHeight,
                      onTap: () => _openSection(context, trailingItems[i]),
                    ),
                    if (i + 1 < trailingItems.length) SizedBox(width: spacing),
                  ],
                ],
              ),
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
                child: const Center(
                  child: Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFE05B4C),
                    size: 30,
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
            padding: const EdgeInsets.symmetric(
              horizontal: AyarSpacing.md,
              vertical: AyarSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Icon(data.icon, color: Colors.white70),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ],
                ),
                const SizedBox(height: AyarSpacing.sm),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AyarTheme.title.copyWith(
                        fontSize: 18,
                        color: Colors.white.withOpacity(0.9),
                      ),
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

class _TrailingActionsRow extends StatelessWidget {
  const _TrailingActionsRow({required this.items});

  final List<_MenuData> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2F2F2F),
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            Expanded(child: _TrailingActionCard(data: items[i])),
            if (i < items.length - 1) const SizedBox(width: AyarSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _TrailingActionCard extends StatelessWidget {
  const _TrailingActionCard({required this.data});

  final _MenuData data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AyarRadii.md),
      onTap:
          () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: data.builder)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(data.icon, color: Colors.white70),
                const SizedBox(height: 6),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: Colors.white70),
          ],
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
      borderRadius: BorderRadius.circular(AyarRadii.lg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(AyarRadii.lg),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: Color(0xFFE05B4C)),
            const SizedBox(width: 8),
            Text(
              'Log Out',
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
