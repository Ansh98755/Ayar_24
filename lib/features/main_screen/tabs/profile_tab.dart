import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/features/profile/view/screens/screens.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/profile_header_card.dart';
import 'package:flutter/material.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          sliver: SliverToBoxAdapter(
            child: _ProfileMenuGrid(
              items: [
                _MenuData(
                  Icons.person_outline,
                  'My Profile',
                  _builders.myProfile,
                ),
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
                _MenuData(
                  Icons.location_on_outlined,
                  'Addresses',
                  _builders.addresses,
                ),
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
                _MenuData(Icons.info_outline, 'Info', _builders.info),
              ],
            ),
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
  Widget info(BuildContext context) => const InfoScreen();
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
        final double cardWidth =
            (constraints.maxWidth - spacing) / 2; // 2 columns, 1 gap
        return Column(
          children: [
            for (int row = 0; row < items.length; row += 2) ...[
              Row(
                children: [
                  _ProfileMenuTile(
                    data: items[row],
                    width: cardWidth,
                    height: tileHeight,
                    onTap: () => _openSection(context, items[row]),
                  ),
                  SizedBox(width: spacing),
                  if (row + 1 < items.length)
                    _ProfileMenuTile(
                      data: items[row + 1],
                      width: cardWidth,
                      height: tileHeight,
                      onTap: () => _openSection(context, items[row + 1]),
                    )
                  else
                    SizedBox(width: cardWidth, height: tileHeight),
                ],
              ),
              if (row + 2 < items.length) SizedBox(height: spacing),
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
                        fontSize: 15,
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
