import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:ayar_app/ui/ayar_material.dart';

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
          child: Stack(
            children: [
              // Product Image
              Positioned.fill(
                child: _ProductImage(image: product.imageUrl),
              ),
              // Dark gray overlay bar at bottom
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF312F30), // Dark gray overlay
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Price
                            Text(
                              '${product.price.toStringAsFixed(3)} KWD',
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.0, // line-height: 100%
                                letterSpacing: 0,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 1),
                            // Product details (name, karat, weight)
                            Text(
                              _formatProductDetails(product),
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                height: 8 / 14, // line-height: 8px (very tight)
                                letterSpacing: 0,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Arrow icon with border - aligned to top
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Container(
                          width: 12,
                          height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF9C9C9C),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.arrow_forward,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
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

  String _formatProductDetails(CategoryProduct product) {
    // TODO: Get actual set type, karat and weight from product model when available
    // For now using placeholder format matching Figma: "Half Set | 18K | 30.22Gm"
    // Using product name as set type for now
    final setType = product.name;
    final karat = '18K'; // Placeholder - should come from product model
    final weight = '30.22Gm'; // Placeholder - should come from product model
    return '$setType | $karat | $weight';
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE5C07B), Color(0xFFB98542)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Icon(Icons.auto_awesome, color: Colors.white, size: 42),
        ),
      );
    }
    return Image.network(
      image,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE5C07B), Color(0xFFB98542)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(Icons.auto_awesome, color: Colors.white, size: 42),
          ),
        );
      },
    );
  }
}

