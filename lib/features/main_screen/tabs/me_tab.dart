import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/widgets/menu_tile.dart';
import 'package:ayar_app/widgets/profile_header_card.dart';
import 'package:flutter/material.dart';

class MeTab extends StatelessWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _MenuData(Icons.person_outline, 'My Profile'),
      _MenuData(Icons.receipt_long_outlined, 'Order History'),
      _MenuData(Icons.verified_user_outlined, 'Verification Status'),
      _MenuData(Icons.account_balance_outlined, 'My Bank Accounts'),
      _MenuData(Icons.location_on_outlined, 'Addresses'),
      _MenuData(Icons.delivery_dining, 'Delivery Delegates'),
      _MenuData(Icons.account_tree_outlined, 'Ayar24 Accounts'),
      _MenuData(Icons.calculate_outlined, 'Price Calculator'),
      _MenuData(Icons.info_outline, 'Info'),
    ];

    return CustomScrollView(
      key: const PageStorageKey('me-tab'),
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
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate((context, index) {
              final tile = tiles[index];
              return MenuTile(icon: tile.icon, title: tile.title, onTap: () {});
            }, childCount: tiles.length),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuData {
  const _MenuData(this.icon, this.title);
  final IconData icon;
  final String title;
}
