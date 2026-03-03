import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/providers/category_providers.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_product_card.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/features/collection/view/widgets/product_filter_bottom_sheet.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/view/screens/product_details_screen.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CollectionProductsScreen extends ConsumerStatefulWidget {
  const CollectionProductsScreen({
    super.key,
    required this.category,
    this.isEmbedded = false,
  });

  final CategorySummary category;
  final bool isEmbedded;

  @override
  ConsumerState<CollectionProductsScreen> createState() =>
      _CollectionProductsScreenState();
}

class _CollectionProductsScreenState
    extends ConsumerState<CollectionProductsScreen> {
  ProductFilterData? _filterData;
  List<CategoryProduct>? _lastProducts;

  RangeValues _calculatePriceRange(List<CategoryProduct> products) {
    if (products.isEmpty) return const RangeValues(0.0, 10000.0);
    final prices = products.map((p) => p.price).toList();
    final min = prices.reduce((a, b) => a < b ? a : b);
    final max = prices.reduce((a, b) => a > b ? a : b);
    return RangeValues(min, max);
  }

  RangeValues _calculateWeightRange(List<CategoryProduct> products) {
    if (products.isEmpty) return const RangeValues(0.0, 1000.0);
    final weights =
        products
            .map((p) {
              final weightStr = p.weightLabel;
              if (weightStr == null) return null;
              return double.tryParse(
                weightStr.replaceAll(RegExp(r'[^0-9.]'), ''),
              );
            })
            .whereType<double>()
            .toList();
    if (weights.isEmpty) return const RangeValues(0.0, 1000.0);
    final min = weights.reduce((a, b) => a < b ? a : b);
    final max = weights.reduce((a, b) => a > b ? a : b);
    return RangeValues(min, max);
  }

  List<CategoryProduct> _applyFilters(List<CategoryProduct> products) {
    var filtered = List<CategoryProduct>.from(products);

    if (_filterData == null) return filtered;

    // Apply price filter
    filtered =
        filtered.where((product) {
          return product.price >= _filterData!.priceRange.start &&
              product.price <= _filterData!.priceRange.end;
        }).toList();

    // Apply weight filter
    if (_filterData!.weightRange.start > 0 ||
        _filterData!.weightRange.end < 1000) {
      filtered =
          filtered.where((product) {
            final weightStr = product.weightLabel;
            if (weightStr == null) return false;
            final weight = double.tryParse(
              weightStr.replaceAll(RegExp(r'[^0-9.]'), ''),
            );
            if (weight == null) return false;
            return weight >= _filterData!.weightRange.start &&
                weight <= _filterData!.weightRange.end;
          }).toList();
    }

    // Apply sorting
    if (_filterData!.dateSort != null) {
      // Note: Products don't have date field, so date sort might not be applicable
      // This would need to be implemented based on actual product model
    }

    if (_filterData!.priceSort != null) {
      filtered.sort((a, b) {
        if (_filterData!.priceSort == PriceSortOption.highToLow) {
          return b.price.compareTo(a.price);
        } else {
          return a.price.compareTo(b.price);
        }
      });
    }

    if (_filterData!.weightSort != null) {
      filtered.sort((a, b) {
        final weightA =
            double.tryParse(
              a.weightLabel?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '0',
            ) ??
            0;
        final weightB =
            double.tryParse(
              b.weightLabel?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '0',
            ) ??
            0;
        if (_filterData!.weightSort == WeightSortOption.highToLow) {
          return weightB.compareTo(weightA);
        } else {
          return weightA.compareTo(weightB);
        }
      });
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(
      categoryProductsProvider(widget.category.id),
    );
    final cart = ref.watch(cartControllerProvider);
    final cartBadgeCount = cart.isEmpty ? null : cart.totalItems;

    // Cache last products so background refresh doesn't show shimmer
    ref.listen(categoryProductsProvider(widget.category.id), (previous, next) {
      next.whenData((data) {
        if (!mounted) return;
        setState(() => _lastProducts = data);
      });
    });

    // If embedded in the main shell, don't use CollectionSectionScaffold.
    // Use ref.read for countdown so the embed does not rebuild every second.
    if (widget.isEmbedded) {
      return Column(
        children: [
          MainScreenAppBar(
            countdownSeconds: ref.read(refreshCountdownProvider),
            onGoldTap: () => GoldGptBottomSheet.show(context),
            onCartTap:
                () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AyarSpacing.md, vertical: 0),
            child: SubAppBar(
              searchPlaceholder: 'Search ${widget.category.name}',
              showFilter: true,
              showCart: true,
              cartBadgeCount: cartBadgeCount,
              onBack: () {
                null;
              },
              onFilter: () async {
                final productsAsync = ref.read(
                  categoryProductsProvider(widget.category.id),
                );
                final products = productsAsync.valueOrNull ?? [];
                final priceRange = _calculatePriceRange(products);
                final weightRange = _calculateWeightRange(products);

                final result = await ProductFilterBottomSheet.show(
                  context,
                  initialPriceRange: _filterData?.priceRange ?? priceRange,
                  initialWeightRange: _filterData?.weightRange ?? weightRange,
                  initialDateSort: _filterData?.dateSort,
                  initialPriceSort: _filterData?.priceSort,
                  initialWeightSort: _filterData?.weightSort,
                  priceMin: priceRange.start,
                  priceMax: priceRange.end,
                  weightMin: weightRange.start,
                  weightMax: weightRange.end,
                );
                if (result != null) {
                  setState(() {
                    _filterData = result;
                  });
                }
              },
              onCart: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
              },
            ),
          ),
          const SizedBox.shrink(),
          Expanded(
            child: productsAsync.when(
              loading: () {
                // During background 15s refresh, keep showing last products so only prices update
                if (_lastProducts != null) {
                  final filteredProducts = _applyFilters(_lastProducts!);
                  if (filteredProducts.isEmpty) {
                    return Center(
                      child: Text(
                        _lastProducts!.isEmpty
                            ? 'No products found in this category.'
                            : 'No products match the selected filters.',
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AyarSpacing.md,
                      vertical: AyarSpacing.md,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.98,
                        ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return CollectionProductCard(
                        product: product,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (_) => ProductDetailsScreen(
                                    productId: product.id,
                                  ),
                            ),
                          );
                        },
                      );
                    },
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AyarSpacing.md,
                    vertical: AyarSpacing.md,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.98, // Width/Height = 196/200 = 0.98
                  ),
                  itemCount: 6,
                  itemBuilder: (context, index) {
                    return const _ProductShimmerCard();
                  },
                );
              },
              error:
                  (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Unable to load products.\nPlease try again.',
                        textAlign: TextAlign.center,
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
              data: (products) {
                final filteredProducts = _applyFilters(products);
                if (filteredProducts.isEmpty) {
                  return Center(
                    child: Text(
                      products.isEmpty
                          ? 'No products found in this category.'
                          : 'No products match the selected filters.',
                      style: AyarTheme.body.copyWith(
                        color: AyarTheme.textPrimary,
                      ),
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AyarSpacing.md,
                    vertical: AyarSpacing.md,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.98, // Width/Height = 196/200 = 0.98
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return CollectionProductCard(
                      product: product,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    ProductDetailsScreen(productId: product.id),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
    }

    // Original behavior when not embedded (for backward compatibility)
    return CollectionSectionScaffold(
      title: null, // SubAppBar handles the header
      showBackButton: false, // SubAppBar handles the back button
      child: Column(
        children: [
          SubAppBar(
            searchPlaceholder: 'Search <Collection Name>',
            showFilter: true,
            showCart: true,
            cartBadgeCount: cartBadgeCount,
            onFilter: () async {
              final productsAsync = ref.read(
                categoryProductsProvider(widget.category.id),
              );
              final products = productsAsync.valueOrNull ?? [];
              final priceRange = _calculatePriceRange(products);
              final weightRange = _calculateWeightRange(products);

              final result = await ProductFilterBottomSheet.show(
                context,
                initialPriceRange: _filterData?.priceRange ?? priceRange,
                initialWeightRange: _filterData?.weightRange ?? weightRange,
                initialDateSort: _filterData?.dateSort,
                initialPriceSort: _filterData?.priceSort,
                initialWeightSort: _filterData?.weightSort,
                priceMin: priceRange.start,
                priceMax: priceRange.end,
                weightMin: weightRange.start,
                weightMax: weightRange.end,
              );
              if (result != null) {
                setState(() {
                  _filterData = result;
                });
              }
            },
            onCart: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
            },
          ),
          const SizedBox.shrink(),
          Expanded(
            child: productsAsync.when(
              loading: () {
                if (_lastProducts != null) {
                  final filteredProducts = _applyFilters(_lastProducts!);
                  if (filteredProducts.isEmpty) {
                    return Center(
                      child: Text(
                        _lastProducts!.isEmpty
                            ? 'No products found in this category.'
                            : 'No products match the selected filters.',
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AyarSpacing.md,
                      vertical: AyarSpacing.md,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.98,
                        ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return CollectionProductCard(
                        product: product,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (_) => ProductDetailsScreen(
                                    productId: product.id,
                                  ),
                            ),
                          );
                        },
                      );
                    },
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AyarSpacing.md,
                    vertical: AyarSpacing.md,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.98, // Width/Height = 196/200 = 0.98
                  ),
                  itemCount: 6,
                  itemBuilder: (context, index) {
                    return const _ProductShimmerCard();
                  },
                );
              },
              error:
                  (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Unable to load products.\nPlease try again.',
                        textAlign: TextAlign.center,
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
              data: (products) {
                final filteredProducts = _applyFilters(products);
                if (filteredProducts.isEmpty) {
                  return Center(
                    child: Text(
                      products.isEmpty
                          ? 'No products found in this category.'
                          : 'No products match the selected filters.',
                      style: AyarTheme.body.copyWith(
                        color: AyarTheme.textPrimary,
                      ),
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AyarSpacing.md,
                    vertical: AyarSpacing.md,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.98, // Width/Height = 196/200 = 0.98
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return CollectionProductCard(
                      product: product,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    ProductDetailsScreen(productId: product.id),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductShimmerCard extends StatelessWidget {
  const _ProductShimmerCard();

  @override
  Widget build(BuildContext context) {
    return AyarShimmer.box();
  }
}
