import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/providers/category_providers.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/screens/product_details_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_product_card.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CollectionProductsScreen extends ConsumerWidget {
  const CollectionProductsScreen({super.key, required this.category});

  final CategorySummary category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(categoryProductsProvider(category.id));
    final cart = ref.watch(cartControllerProvider);
    final cartBadgeCount = cart.isEmpty ? null : cart.totalItems;
    
    return CollectionSectionScaffold(
      title: category.name,
      child: Column(
        children: [
          SubAppBar(
            searchPlaceholder: 'Search <Collection Name>',
            showFilter: true,
            showCart: true,
            cartBadgeCount: cartBadgeCount,
            onCart: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
          const SizedBox.shrink(),
          Expanded(
            child: productsAsync.when(
              loading:
                  () => GridView.builder(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.98, // Width/Height = 196/200 = 0.98
                        ),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      return const _ProductShimmerCard();
                    },
                  ),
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
                if (products.isEmpty) {
                  return Center(
                    child: Text(
                      'No products found in this category.',
                      style: AyarTheme.body.copyWith(
                        color: AyarTheme.textPrimary,
                      ),
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.98, // Width/Height = 196/200 = 0.98
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return CollectionProductCard(
                      product: product,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (_) => ProductDetailsScreen(product: product),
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
