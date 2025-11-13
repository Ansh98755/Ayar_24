import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/widgets/ayar_grid_card.dart';
import 'package:ayar_app/widgets/section_header.dart';
import 'package:flutter/material.dart';

class CollectionTab extends StatefulWidget {
  const CollectionTab({super.key});

  @override
  State<CollectionTab> createState() => _CollectionTabState();
}

class _CollectionTabState extends State<CollectionTab> {
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Colors.amber,
      onRefresh: _refresh,
      child: CustomScrollView(
        key: const PageStorageKey('collection-tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          MainScreenAppBarSliver(
            onRefresh: _refresh,
            onGoldTap: () {},
            onBellTap: () {},
          ),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'COLLECTION',
              trailing: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.white.withOpacity(0.1),
                ),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
          _loading
              ? SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const _CollectionShimmer(),
                    childCount: 4,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.9,
                  ),
                ),
              )
              : SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        AyarGridCard(label: 'Necklace', onTap: () {}),
                    childCount: 8,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.9,
                  ),
                ),
              ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

class _CollectionShimmer extends StatelessWidget {
  const _CollectionShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
