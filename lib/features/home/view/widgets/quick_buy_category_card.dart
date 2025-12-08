import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/home/repository/home_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuickBuyCategoryCard extends ConsumerStatefulWidget {
  const QuickBuyCategoryCard({super.key, required this.item});

  final QuickBuyItem item;

  @override
  ConsumerState<QuickBuyCategoryCard> createState() =>
      _QuickBuyCategoryCardState();
}

class _QuickBuyCategoryCardState
    extends ConsumerState<QuickBuyCategoryCard> {
  int _currentIndex = 0;

  Widget _buildImage(CategoryProduct? currentProduct) {
    final imageUrl =
        (currentProduct != null && currentProduct.imageUrl.isNotEmpty)
            ? currentProduct.imageUrl
            : widget.item.thumbnailUrl;

    if (imageUrl.isEmpty) {
      return const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
        size: 16,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return const Center(
            child: SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: AyarTheme.gold,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
            size: 16,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.item.products;
    final currentProduct =
        products.isNotEmpty ? products[_currentIndex % products.length] : null;
    final cart = ref.watch(cartControllerProvider);
    final currentQuantity =
        currentProduct != null ? cart.quantityForProduct(currentProduct.id) : 0;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF4A4A4A), // Dark grey background from Figma
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Weight & Brand with Arrows
          Expanded(
            child: Row(
              children: [
                // Left Arrow
                InkWell(
                  onTap: products.length > 1
                      ? () {
                          setState(() {
                            _currentIndex =
                                (_currentIndex - 1 + products.length) %
                                products.length;
                          });
                        }
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.arrow_back_ios_rounded,
                      color: products.length > 1 ? Colors.white70 : Colors.white10,
                      size: 16,
                    ),
                  ),
                ),

                // Content
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.item.label,
                              style: AyarTheme.title.copyWith(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 1,
                              width: 30,
                              color: AyarTheme.gold.withOpacity(0.5),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currentProduct?.name.isNotEmpty == true
                                  ? currentProduct!.name
                                  : widget.item.brand,
                              style: AyarTheme.hint.copyWith(
                                color: Colors.white70,
                                fontSize: 9,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            if (currentProduct != null)
                              Text(
                                '${currentProduct.price.toStringAsFixed(3)} KD',
                                style: AyarTheme.title.copyWith(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Image
                      if (products.isNotEmpty || widget.item.thumbnailUrl.isNotEmpty)
                        Container(
                          width: 60,
                          height: 80,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF8E8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: _buildImage(currentProduct),
                        ),
                    ],
                  ),
                ),

                // Right Arrow
                InkWell(
                  onTap: products.length > 1
                      ? () {
                          setState(() {
                            _currentIndex = (_currentIndex + 1) % products.length;
                          });
                        }
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: products.length > 1 ? Colors.white70 : Colors.white10,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 4),

          // Dots Indicator (max 3, based on featured products count)
          if (products.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                products.length > 3 ? 3 : products.length,
                (index) {
                  // Map currentIndex into one of the visible dots
                  final int activeDot;
                  if (products.length <= 3) {
                    activeDot = _currentIndex;
                  } else {
                    final double groupSize = products.length / 3;
                    activeDot = (_currentIndex / groupSize).floor().clamp(0, 2);
                  }
                  final isActive = index == activeDot;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: isActive ? 5 : 3,
                  height: isActive ? 5 : 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? AyarTheme.gold : Colors.white24,
                  ),
                );
              }),
            ),
          const SizedBox(height: 6),

          // Action area: cart + buy-now or quantity stepper
          Row(
            children: [
              // Cart Button with optional tick
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AyarTheme.gold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: currentProduct != null
                          ? () {
                              if (cart.isUpdating) return;
                              ref
                                  .read(cartControllerProvider)
                                  .incrementProduct(
                                    currentProduct,
                                    context: context,
                                  );
                            }
                          : null,
                      icon: const Icon(
                        Icons.shopping_cart_outlined,
                        color: AyarTheme.charcoal,
                        size: 20,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  if (currentQuantity > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AyarTheme.charcoal,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.check,
                            size: 10,
                            color: AyarTheme.gold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              // Right side: Buy Now (when empty) or quantity controls (when added)
              Expanded(
                child:
                    currentQuantity == 0
                        ? OutlinedButton(
                            onPressed: currentProduct != null
                                ? () {
                                    if (cart.isUpdating) return;
                                    ref
                                        .read(cartControllerProvider)
                                        .addProduct(
                                          currentProduct,
                                          quantity: 1,
                                          context: context,
                                        );
                                  }
                                : null,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white38),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              'Buy Now',
                              style: TextStyle(
                                fontFamily: 'Cinzel',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B3B3B),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            child: Row(
                              children: [
                                _QuickQtyButton(
                                  icon: Icons.remove,
                                  onTap: () {
                                    if (currentProduct == null) return;
                                    if (cart.isUpdating) return;
                                    ref
                                        .read(cartControllerProvider)
                                        .decrementProduct(
                                          currentProduct,
                                          context: context,
                                        );
                                  },
                                ),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      '$currentQuantity',
                                      style: AyarTheme.title.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                _QuickQtyButton(
                                  icon: Icons.add,
                                  onTap: () {
                                    if (currentProduct == null) return;
                                    if (cart.isUpdating) return;
                                    ref
                                        .read(cartControllerProvider)
                                        .incrementProduct(
                                          currentProduct,
                                          context: context,
                                        );
                                  },
                                ),
                              ],
                            ),
                          ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickQtyButton extends StatelessWidget {
  const _QuickQtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: Material(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Icon(
            icon,
            size: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
