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
    return AspectRatio(
      aspectRatio: 0.2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Ink(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Product Image - Full size background
                _ProductImage(image: product.imageUrl),
                // Dark gray overlay bar at bottom - positioned over the image
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF4D4D4D), // Dark gray overlay
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(8.r),
                        bottom: Radius.circular(8.r),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(12.w, 8, AyarSpacing.md, 8),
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
                                  fontSize:
                                      20.sp, // Increased from 18 to 20.sp for better visibility
                                  fontWeight: FontWeight.w700,
                                  height: 1.0, // line-height: 100%
                                  letterSpacing: 0,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 8),
                              // Product details - Below price (without product name)
                              Text(
                                _formatProductDetails(product),
                                style: TextStyle(
                                  fontFamily: AyarTheme.primaryFontFamily,
                                  fontSize:
                                      18.sp, // Increased from 16 to 18.sp for better visibility
                                  fontWeight: FontWeight.w400,
                                  height:
                                      8 /
                                      18, // Updated line-height ratio for new font size
                                  letterSpacing: 0,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatProductDetails(CategoryProduct product) {
    // Only show weight and purity from API; no hardcoded fallbacks
    final purity = product.purityDisplay;
    final weight = product.weightLabel;
    if (purity != null &&
        purity.isNotEmpty &&
        weight != null &&
        weight.isNotEmpty) {
      return '$purity | $weight';
    }
    if (purity != null && purity.isNotEmpty) return purity;
    if (weight != null && weight.isNotEmpty) return weight;
    return '—';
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
      child:
          image.isEmpty
              ? const Center(
                child: Icon(Icons.auto_awesome, color: Colors.white, size: 42),
              )
              : Image.network(
                image,
                fit:
                    BoxFit.cover, // Cover the space up to the edges of the card
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) {
                  return const Center(
                    child: Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 42,
                    ),
                  );
                },
              ),
    );
  }
}
