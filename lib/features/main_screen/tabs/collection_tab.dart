import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/features/collection/view/screens/collection_products_screen.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/section_header.dart'; // still fine to keep
import 'package:ayar_app/ui/ayar_material.dart';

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
      color: AyarTheme.gold,
      onRefresh: _refresh,
      child: CustomScrollView(
        key: const PageStorageKey('collection-tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 🔒 Ayar app bar – unchanged
          MainScreenAppBarSliver(
            onRefresh: _refresh,
            onGoldTap: () => GoldGptBottomSheet.show(context),
            onBellTap: () => NotificationLauncher.open(context),
          ),

          // ===== HEADER:  ── COLLECTION ──   (cart button on the right) =====
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.25),
                      thickness: 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'COLLECTION',
                    style: AyarTheme.title.copyWith(
                      fontSize: 32,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.25),
                      thickness: 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _TrailingCartButton(onTap: () {}),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),

          // ===== GRID =====
          _loading ? _loadingGrid() : _contentGrid(context),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  SliverPadding _loadingGrid() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => const _CollectionShimmer(),
          childCount: 6,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 0.85,
        ),
      ),
    );
  }

  SliverPadding _contentGrid(BuildContext context) {
    final List<_CollectionTileData> tiles = List.generate(6, (index) {
      final category = kCollections[index % kCollections.length];
      return _CollectionTileData(category: category);
    });

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          final tile = tiles[index];
          return _CollectionTile(
            title: tile.category.name,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (_) => CollectionProductsScreen(category: tile.category),
                ),
              );
            },
          );
        }, childCount: tiles.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 0.85,
        ),
      ),
    );
  }
}

class _CollectionTileData {
  const _CollectionTileData({required this.category});

  final CollectionCategory category;
}

class _TrailingCartButton extends StatelessWidget {
  const _TrailingCartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        // cart icon – you can swap with your custom icon later
        child: const Icon(
          Icons.shopping_cart_outlined,
          color: Colors.white70,
          size: 18,
        ),
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const double radius = 20;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Ink(
        decoration: BoxDecoration(
          color: const Color(0xFF3A3536),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.55),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // TODO: replace with your real product image / NetworkImage
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF5B5858), Color(0xFF2C2A2B)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // subtle dark vignette to match the mock
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.45),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // title at bottom-left, like "Necklace"
              Positioned(
                left: 12,
                bottom: 10,
                child: Text(
                  title,
                  style: AyarTheme.title.copyWith(
                    fontSize: 18,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.7),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionShimmer extends StatelessWidget {
  const _CollectionShimmer();

  @override
  Widget build(BuildContext context) {
    const double radius = 20;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Colors.white.withOpacity(0.05),
      ),
    );
  }
}
