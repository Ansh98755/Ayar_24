import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CollectionProductCard extends StatelessWidget {
  const CollectionProductCard({super.key, required this.product, this.onTap});

  final CategoryProduct product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE7D27A).withOpacity(0.102), // #E7D27A1A = 26/255 ≈ 0.102
              blurRadius: 10,
              spreadRadius: 2,
              offset: Offset.zero,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Image - Fixed height area
              Expanded(
                child: _ProductImage(image: product.imageUrl),
              ),
              // Dark gray overlay bar at bottom
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF312F30), // Dark gray overlay
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(16),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Price - First line with big text
                          Text(
                            '${product.price.toStringAsFixed(3)} KWD',
                            style: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize: 20.sp, // Increased from 18 to 20.sp for better visibility
                              fontWeight: FontWeight.w700,
                              height: 1.0, // line-height: 100%
                              letterSpacing: 0,
                              color: Colors.white,
                            ),
                          ),
                          // Product details - Below price (without product name)
                          Text(
                            _formatProductDetails(product),
                            style: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize: 16.sp, // Increased from 14 to 16.sp for better visibility
                              fontWeight: FontWeight.w400,
                              height: 8 / 14, // line-height: 8px
                              letterSpacing: 0,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Forward arrow icon - vertically centered, using asset image
                    Image.asset(
                      'assets/images/product_card_forward_icon.png',
                      width: 12,
                      height: 20,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) {
                        // Fallback if asset not found
                        return const SizedBox(width: 12, height: 20);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatProductDetails(CategoryProduct product) {
    // Remove product name, only show karat and weight
    final karat = product.karatLabel ?? '18K';
    final weight = product.weightLabel ?? '30.22Gm';
    return '$karat | $weight';
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    // Fixed size container for consistent image display
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE5C07B), Color(0xFFB98542)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: image.isEmpty
          ? const Center(
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 42),
            )
          : Image.network(
              image,
              fit: BoxFit.cover, // Cover the space up to the edges of the card
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) {
                return const Center(
                  child: Icon(Icons.auto_awesome, color: Colors.white, size: 42),
                );
              },
            ),
    );
  }
}
