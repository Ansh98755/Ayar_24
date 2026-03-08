import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/providers/category_providers.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/screens/collection_products_screen.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class CollectionTab extends ConsumerWidget {
  const CollectionTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ensure cart is loaded
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(cartControllerProvider).ensureLoaded(),
    );

    final selectedCategory = ref.watch(selectedCollectionCategoryProvider);

    debugPrint(
      '[HARDWARE_BACK] CollectionTab build - Selected category: ${selectedCategory?.name ?? "null"}',
    );

    // If a category is selected, show the products screen within the tab
    if (selectedCategory != null) {
      debugPrint(
        '[HARDWARE_BACK] CollectionTab: Showing CollectionProductsScreen for category: ${selectedCategory.name}',
      );
      return CollectionProductsScreen(
        category: selectedCategory,
        isEmbedded: true,
      );
    }

    debugPrint('[HARDWARE_BACK] CollectionTab: Showing category grid');

    // Otherwise, show the category grid
    final categoriesAsync = ref.watch(rootCategoriesProvider);
    return Column(
      children: [
        MainScreenAppBar(
          countdownSeconds: ref.watch(refreshCountdownProvider),
          onGoldTap: () => GoldGptBottomSheet.show(context),
          onCartTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AyarTheme.gold,
            onRefresh: () async {
              final _ = await ref.refresh(rootCategoriesProvider.future);
            },
            child: CustomScrollView(
              key: const PageStorageKey('collection-tab'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AyarSpacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Align(
                                alignment: Alignment.centerRight,
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  child: Image.asset(
                                    'assets/icons/collection_left_icon.png',
                                    height: 20,
                                    fit: BoxFit.fitWidth,
                                    alignment: Alignment.centerRight,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'COLLECTION',
                          style: AyarTheme.title.copyWith(
                            fontSize: 32.h,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  child: Image.asset(
                                    'assets/icons/collection_right_icon.png',
                                    height: 20,
                                    fit: BoxFit.fitWidth,
                                    alignment: Alignment.centerLeft,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        _TrailingCartButton(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                categoriesAsync.when(
                  loading: () => _loadingGrid(),
                  error: (_, __) => _errorState(),
                  data:
                      (categories) =>
                          categories.isEmpty
                              ? _emptyState()
                              : _contentGrid(context, ref, categories),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  SliverPadding _loadingGrid() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => const _CollectionShimmer(),
          childCount: 6,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.32, // Width/Height = 192.23/146 ≈ 1.32
        ),
      ),
    );
  }

  SliverToBoxAdapter _errorState() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Icon(Icons.warning_amber_rounded, color: AyarTheme.danger),
            const SizedBox(height: 8),
            Text(
              'Unable to load collections.\nPull to refresh.',
              textAlign: TextAlign.center,
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _emptyState() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Text(
          'No collections available.',
          textAlign: TextAlign.center,
          style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
        ),
      ),
    );
  }

  SliverPadding _contentGrid(
    BuildContext context,
    WidgetRef ref,
    List<CategorySummary> categories,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AyarSpacing.md, vertical: AyarSpacing.md),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          final category = categories[index];
          return _CollectionTile(
            category: category,
            onTap: () {
              ref.read(selectedCollectionCategoryProvider.notifier).state =
                  category;
            },
          );
        }, childCount: categories.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.32, // Width/Height = 192.23/146 ≈ 1.32
        ),
      ),
    );
  }
}

class _TrailingCartButton extends ConsumerWidget {
  const _TrailingCartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartControllerProvider);
    final badgeCount = cart.isEmpty ? null : cart.totalItems;

    return SizedBox(
      height: 56.h,
      width: 48.w,
      child: InkWell(
        onTap: onTap,
        // 1. Matches the ripple shape to the background shape
        borderRadius: BorderRadius.circular(25.r),
        child: Ink(
          padding: EdgeInsets.all(15.w), // Increased padding to match the visual scale
          decoration: BoxDecoration(
            color: const Color(0xFF404040),
            // 2. This is the missing piece that shapes the background
            borderRadius: BorderRadius.circular(25.r),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset(
                "assets/icons/collection_cart.svg",
                height: 20.h, // Adjusted slightly for the design's proportions
                fit: BoxFit.contain,
              ),
              if ((badgeCount ?? 0) > 0)
                Positioned(
                  right: -8, // Adjusted to sit better on the curved edge
                  top: -12,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AyarTheme.gold,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '$badgeCount',
                      textAlign: TextAlign.center,
                      style: AyarTheme.hint.copyWith(
                        fontSize: 12, // Reduced from 18 to fit standard badge sizes
                        color: AyarTheme.charcoal,
                        fontWeight: FontWeight.bold,
                      ),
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

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.category, this.onTap});

  final CategorySummary category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    double radius = 16.r;

    return SizedBox(
      height: 146.h,
      width: 192.w,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE7D27A).withOpacity(0.10), // Exact 10% from Figma
                blurRadius: 10,
                spreadRadius: 2,
                offset: Offset.zero, // X: 0, Y: 0
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Category Image
                if (category.thumbnailUrl.isNotEmpty)
                  Image.network(
                    category.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return _fallbackCategoryBackground();
                    },
                  )
                else
                  _fallbackCategoryBackground(),

                // Gradient overlay at bottom
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      // Updated stops to match the 0%, 0%, 100% in the image
                      stops: [0.0, 0.0, 1.9],
                      colors: [
                        Color(0x00000000), // First #000000 at 0% (Transparent)
                        Color(0x00000000), // Second #000000 at 0% (Transparent)
                        Color(0xFF312F30), // #312F30 at 100% (Opaque)
                      ],
                    ),
                  ),
                ),

                // Category name at bottom center
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Text(
                      category.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontSize: 24.h,
                        fontWeight: FontWeight.w400,
                        height: 1.0, // line-height: 100%
                        letterSpacing: 0,
                        color: Colors.white,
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

Widget _fallbackCategoryBackground() {
  return Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF5B5858), Color(0xFF2C2A2B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
  );
}

class _CollectionShimmer extends StatelessWidget {
  const _CollectionShimmer();

  @override
  Widget build(BuildContext context) {
    const double radius = 20;
    return AyarShimmer.box(radius: BorderRadius.circular(16.r));
  }
}
