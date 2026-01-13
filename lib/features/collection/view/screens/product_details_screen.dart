import 'dart:io';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/product_review_widgets.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final CategoryProduct product;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _currentImageIndex = 0;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    // Product details screen does not hit an API right now; log the payload we already have.
    final product = widget.product;
    debugPrint(
      '[PRODUCT_DETAIL][INIT] Showing product id=${product.id}, name=${product.name}, price=${product.price}, image=${product.imageUrl}, shortDesc=${product.shortDescription ?? ''}',
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(cartControllerProvider).ensureLoaded(),
    );
  }

  Future<void> _shareProduct() async {
    HapticFeedback.lightImpact();
    
    final product = widget.product;
    
    // Generate dummy product link (will be replaced with actual API response later)
    final productLink = 'https://qaayar24gold.consulttechies.com/products/${product.id}';
    
    // Create share text
    final shareText = '${product.name}\n\n'
        '${product.shortDescription ?? "Check out this amazing product!"}\n\n'
        'Price: ${product.price.toStringAsFixed(3)} KWD\n\n'
        'View product: $productLink';
    
    try {
      // If product has an image, download and share it along with text
      if (product.imageUrl.isNotEmpty) {
        await _shareWithImage(product.imageUrl, shareText);
      } else {
        // Share only text if no image
        await Share.share(shareText);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share product: $e'),
          backgroundColor: AyarTheme.danger,
        ),
      );
    }
  }

  Future<void> _shareWithImage(String imageUrl, String text) async {
    try {
      // Download the image
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode != 200) {
        // If image download fails, share text only
        await Share.share(text);
        return;
      }

      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final fileName = 'product_${widget.product.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = path.join(tempDir.path, fileName);

      // Save image to temporary file
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      // Share image and text
      final xFile = XFile(filePath);
      await Share.shareXFiles(
        [xFile],
        text: text,
        subject: widget.product.name,
      );

      // Clean up: delete temporary file after a delay
      Future.delayed(const Duration(seconds: 5), () async {
        try {
          if (await file.exists()) {
            await file.delete();
          }
        } catch (_) {
          // Ignore cleanup errors
        }
      });
    } catch (e) {
      // If image sharing fails, fall back to text-only sharing
      await Share.share(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CartController>(
      cartControllerProvider,
      (previous, next) {
        final message = next.errorMessage;
        if (message != null && message != previous?.errorMessage && mounted) {
          showApiErrorDialog(context, message: message);
        }
      },
    );
    final cart = ref.watch(cartControllerProvider);
    final product = widget.product;
    final existing = cart.itemForProduct(product.id);
    final bool exists = existing != null;

    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h), // Responsive padding
              child: Row(
                children: [
                  _CircleIconButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  SizedBox(width: 12.w), // Responsive spacing
                  Expanded(
                    child: Text(
                      'Product Details',
                      style: AyarTheme.title.copyWith(fontSize: 22.sp), // Increased from 20 to 22.sp
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(width: 12.w), // Responsive spacing
                  _CircleIconButton(
                    icon: Icons.shopping_cart_outlined,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                    badge: cart.isEmpty ? null : cart.totalItems,
                  ),
                ],
              ),
            ),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w), // Responsive padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h), // Responsive spacing
                    _ProductHero(
                      product: product,
                      currentIndex: _currentImageIndex,
                      onShare: _shareProduct,
                      onPageChanged: (index) {
                        setState(() => _currentImageIndex = index);
                      },
                    ),
                    SizedBox(height: 16.h), // Responsive spacing
                    Text(
                      product.name,
                      style: AyarTheme.title.copyWith(
                        fontSize: 26.sp, // Increased from 24 to 26.sp
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8.h), // Responsive spacing
                    if (product.shortDescription != null &&
                        product.shortDescription!.isNotEmpty)
                      Text(
                        product.shortDescription!,
                        style: AyarTheme.body.copyWith(
                          fontSize: 17.sp, // Increased from 15 to 17.sp
                          color: Colors.white70,
                        ),
                      ),
                    SizedBox(height: 24.h), // Responsive spacing
                    _SpecificationsGrid(product: product),
                    SizedBox(height: 32.h), // Responsive spacing
                    const Divider(color: Colors.white24),
                    SizedBox(height: 24.h), // Responsive spacing
                    ProductReviewsSection(productId: product.id),
                    SizedBox(height: 100.h), // Space for bottom bar - Responsive spacing
                  ],
                ),
              ),
            ),
            // Bottom bar
            _BottomBar(
              price: exists
                  ? (existing.subTotalValue != 0
                      ? existing.subTotalValue
                      : existing.unitPriceValue * existing.quantity)
                  : product.price * _qty,
              label: exists ? 'Go to Cart' : 'Add to Cart',
              onTap: () async {
                if (cart.isUpdating) return;
                if (exists) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                } else {
                  await ref.read(cartControllerProvider).addProduct(
                        product,
                        quantity: _qty,
                        context: context,
                      );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductHero extends StatelessWidget {
  const _ProductHero({
    required this.product,
    required this.currentIndex,
    required this.onShare,
    required this.onPageChanged,
  });

  final CategoryProduct product;
  final int currentIndex;
  final VoidCallback onShare;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    // Get images from product - use pictureUrls if available, otherwise fall back to imageUrl
    final images = product.pictureUrls.isNotEmpty 
        ? product.pictureUrls 
        : (product.imageUrl.isNotEmpty ? [product.imageUrl] : <String>[]);
    // Only show indicators if there are multiple images
    final imageCount = images.length;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: AspectRatio(
            aspectRatio: 1,
            child: images.isEmpty
                ? Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.auto_awesome,
                        size: 72,
                        color: Colors.white,
                      ),
                    ),
                  )
                : imageCount > 1
                    ? PageView.builder(
                        itemCount: imageCount,
                        onPageChanged: onPageChanged,
                        itemBuilder: (context, index) {
                          return Image.network(
                            images[index],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.auto_awesome,
                                    size: 72,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      )
                    : Image.network(
                        images[0],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.auto_awesome,
                                size: 72,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ),
        // Share icon overlay
        Positioned(
          top: 12,
          left: 12,
          child: GestureDetector(
            onTap: onShare,
            child: Container(
              width: 40.w, // Responsive width
              height: 40.h, // Responsive height
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.share_outlined,
                color: Colors.white,
                size: 20.w, // Responsive icon size
              ),
            ),
          ),
        ),
        // Carousel indicators
        if (imageCount > 1)
          Positioned(
            bottom: 12.h, // Responsive bottom position
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(imageCount, (index) {
                return Container(
                  width: 8.w, // Responsive width
                  height: 8.h, // Responsive height
                  margin: EdgeInsets.symmetric(horizontal: 4.w), // Responsive margin
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == currentIndex
                        ? AyarTheme.gold
                        : Colors.white.withOpacity(0.3),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _SpecificationsGrid extends StatelessWidget {
  const _SpecificationsGrid({required this.product});

  final CategoryProduct product;

  @override
  Widget build(BuildContext context) {
    // Use specification attributes when available and fall back gracefully.
    final productId =
        (product.sku != null && product.sku!.isNotEmpty)
            ? product.sku!
            : 'BN-${product.id.toString().padLeft(6, '0')}';
    final weight = product.weightLabel ?? '24.65 Gm';
    final karat = product.karatLabel ?? '18K';

    final items = [
      {'label': 'Product ID', 'value': productId},
      {'label': 'Weight', 'value': weight},
      {'label': 'Karat', 'value': karat},
    ];

    return Row(
      children: List.generate(items.length, (index) {
        final entry = items[index];
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index == items.length - 1 ? 0 : 10.w), // Responsive margin
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h), // Responsive padding
            decoration: BoxDecoration(
              color: AyarTheme.surface,
              borderRadius: BorderRadius.circular(18.r), // Responsive border radius
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['label']!,
                  style: AyarTheme.hint.copyWith(
                    color: Colors.white70,
                    fontSize: 15.sp, // Increased from 13 to 15.sp
                  ),
                ),
                SizedBox(height: 4.h), // Responsive spacing
                Text(
                  entry['value']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 17.sp, // Increased from 15 to 17.sp
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.price,
    required this.label,
    required this.onTap,
  });

  final double price;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h), // Responsive padding
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Price',
                    style: AyarTheme.hint.copyWith(
                      fontSize: 15.sp, // Increased from 13 to 15.sp
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 2.h), // Responsive spacing
                  Text(
                    '${price.toStringAsFixed(3)} KWD',
                    style: AyarTheme.title.copyWith(
                      fontSize: 22.sp, // Increased from 20 to 22.sp
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            AyarButton(
              label: label,
              onPressed: onTap,
              expanded: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    this.onTap,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40.w, // Responsive width
            height: 40.h, // Responsive height
            decoration: BoxDecoration(
              color: AyarTheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          if ((badge ?? 0) > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AyarTheme.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: AyarTheme.hint.copyWith(
                    fontSize: 9,
                    color: AyarTheme.charcoal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
