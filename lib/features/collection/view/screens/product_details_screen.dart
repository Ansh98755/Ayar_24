import 'dart:io';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/controller/product_details_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/model/product_details_models.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/product_review_widgets.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/widgets/cart_error_snack.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final int productId;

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
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(cartControllerProvider).ensureLoaded(),
    );
  }

  Future<void> _shareProduct(ProductDetails product) async {
    HapticFeedback.lightImpact();

    final productLink =
        'https://qaayar24gold.consulttechies.com/products/${product.id}';

    final currentPrice =
        ref
            .read(productDetailsControllerProvider(widget.productId))
            .currentPrice;

    // Create share text
    final shareText =
        '${product.name}\n\n'
        '${product.shortDescription ?? "Check out this amazing product!"}\n\n'
        'Price: ${currentPrice.toStringAsFixed(3)} KWD\n\n'
        'View product: $productLink';

    try {
      // If product has images, download and share first image
      if (product.pictureModels.isNotEmpty) {
        final imageUrl =
            product.pictureModels.first.fullSizeImageUrl ??
            product.pictureModels.first.imageUrl;
        if (imageUrl.isNotEmpty) {
          await _shareWithImage(imageUrl, shareText, product.name);
          return;
        }
      }
      // Share only text if no image
      await Share.share(shareText);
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

  void _showItemAddedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => const _ItemAddedDialog(),
    );
  }

  Future<void> _shareWithImage(
    String imageUrl,
    String text,
    String productName,
  ) async {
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
      final fileName =
          'product_${widget.productId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = path.join(tempDir.path, fileName);

      // Save image to temporary file
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      // Share image and text
      final xFile = XFile(filePath);
      await Share.shareXFiles([xFile], text: text, subject: productName);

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
    ref.listen<CartController>(cartControllerProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage && mounted) {
        showCartErrorSnackBar(context, message);
      }
    });
    final cart = ref.watch(cartControllerProvider);
    final state = ref.watch(productDetailsControllerProvider(widget.productId));
    final controller = ref.read(
      productDetailsControllerProvider(widget.productId).notifier,
    );

    if (state.loading) {
      return Scaffold(
        backgroundColor: AyarTheme.charcoal,
        body: Column(
          children: [
            MainScreenAppBar(
              onGoldTap: () => GoldGptBottomSheet.show(context),
              onBellTap: () => NotificationLauncher.open(context),
            ),
            Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              ),
            ),
          ],
        ),
      );
    }

    if (state.error != null || state.productDetails == null) {
      return Scaffold(
        backgroundColor: AyarTheme.charcoal,
        body: Column(
          children: [
            MainScreenAppBar(
              onGoldTap: () => GoldGptBottomSheet.show(context),
              onBellTap: () => NotificationLauncher.open(context),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: AyarTheme.danger,
                      size: 48,
                    ),
                    SizedBox(height: 16),
                    Text(
                      state.error ?? 'Failed to load product details',
                      style: AyarTheme.body,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    AyarButton(
                      label: 'Retry',
                      onPressed:
                          () => controller.loadProductDetails(widget.productId),
                      expanded: false,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final product = state.productDetails!;
    final existing = cart.itemForProduct(product.id);
    final bool exists = existing != null;
    final currentPrice = state.currentPrice * _qty;

    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: Column(
        children: [
          // MainScreenAppBar - matches collection tab positioning exactly
          MainScreenAppBar(
            onGoldTap: () => GoldGptBottomSheet.show(context),
            onBellTap: () => NotificationLauncher.open(context),
          ),
          // SubAppBar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: SubAppBar(
              showFilter: false,
              showCart: true,
              cartBadgeCount: cart.isEmpty ? null : cart.totalItems,
              centerContent: const SubAppBarCenter(title: 'Product Details'),
              onCart: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
              },
            ),
          ),
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
              ), // Responsive padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h), // Responsive spacing
                  _ProductHero(
                    pictureModels: product.pictureModels,
                    defaultPicture: product.defaultPictureModel,
                    currentIndex: _currentImageIndex,
                    onShare: () => _shareProduct(product),
                    onPageChanged: (index) {
                      setState(() => _currentImageIndex = index);
                    },
                  ),
                  SizedBox(height: 16.h), // Responsive spacing
                  Text(
                    product.name,
                    style: AyarTheme.title.copyWith(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h), // Responsive spacing
                  if (product.shortDescription != null &&
                      product.shortDescription!.isNotEmpty)
                    Text(
                      product.shortDescription!,
                      style: AyarTheme.body.copyWith(
                        fontSize: 22.sp,
                        color: Colors.white70,
                      ),
                    ),
                  SizedBox(height: 24.h), // Responsive spacing
                  // SKU and Availability in correct "SKU: 67660" style
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.currentSku != null &&
                            state.currentSku!.isNotEmpty) ...[
                          RichText(
                            text: TextSpan(
                              style: AyarTheme.body.copyWith(
                                fontSize: 24.sp,
                                color: Colors.white,
                                height: 28 / 20,
                                fontWeight: FontWeight.w400,
                              ),
                              children: [
                                const TextSpan(text: 'SKU: '),
                                TextSpan(
                                  text: state.currentSku!,
                                  style: AyarTheme.body.copyWith(
                                    fontSize: 24.sp,
                                    color: AyarTheme.gold.withOpacity(0.9),
                                    height: 28 / 20,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                        ],
                        RichText(
                          text: TextSpan(
                            style: AyarTheme.body.copyWith(
                              fontSize: 24.sp,
                              color: Colors.white,
                              height: 28 / 20,
                              fontWeight: FontWeight.w400,
                            ),
                            children: [
                              const TextSpan(text: 'Availability: '),
                              TextSpan(
                                text: state.currentStockAvailability,
                                style: AyarTheme.body.copyWith(
                                  fontSize: 24.sp,
                                  color: AyarTheme.gold.withOpacity(0.9),
                                  height: 28 / 20,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (state.currentProductWeight != null ||
                            product.productPrice.productWeight != null) ...[
                          SizedBox(height: 8.h),
                          RichText(
                            text: TextSpan(
                              style: AyarTheme.body.copyWith(
                                fontSize: 24.sp,
                                color: Colors.white,
                                height: 28 / 20,
                                fontWeight: FontWeight.w400,
                              ),
                              children: [
                                const TextSpan(text: 'Weight: '),
                                TextSpan(
                                  text:
                                      state.currentProductWeight ??
                                      product.productPrice.productWeight ??
                                      'N/A',
                                  style: AyarTheme.body.copyWith(
                                    fontSize: 24.sp,
                                    color: AyarTheme.gold.withOpacity(0.9),
                                    height: 28 / 20,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Responsive spacing
                  //add a divider upto complete width of the screen
                  Container(
                    width: double.infinity,
                    height: 1,
                    color: Colors.white.withOpacity(0.08),
                  ),
                  SizedBox(height: 24.h), // Responsive spacing
                  _SpecificationsGrid(
                    productId: widget.productId,
                    weight:
                        state.currentProductWeight ??
                        product.productPrice.productWeight,
                    purityType: product.purityType,
                    weightAttribute:
                        product.productAttributes.isNotEmpty
                            ? product.productAttributes.first
                            : null,
                    selectedWeightValueId: state.selectedWeightValueId,
                    updatingWeight: state.updatingAttributes,
                    onWeightChanged:
                        product.productAttributes.isNotEmpty
                            ? (valueId) async {
                              await controller.selectWeight(
                                product.productAttributes.first.id,
                                valueId,
                              );
                            }
                            : null,
                  ),
                  SizedBox(height: 32.h), // Responsive spacing
                  if (product.pickupPoints.isNotEmpty) ...[
                    const Divider(color: Colors.white24),
                    SizedBox(height: 24.h), // Responsive spacing
                    // Available At section
                    _AvailableAtSection(pickupPoints: product.pickupPoints),
                    SizedBox(height: 32.h),
                  ],
                  const Divider(color: Colors.white24),
                  SizedBox(height: 24.h), // Responsive spacing
                  // Only show reviews if user is logged in
                  Builder(
                    builder: (context) {
                      final session = ref.watch(appSessionControllerProvider);
                      final isLoggedIn = session.valueOrNull?.loggedIn ?? false;
                      if (!isLoggedIn) {
                        return const SizedBox.shrink();
                      }
                      return ProductReviewsSection(productId: product.id);
                    },
                  ),
                  SizedBox(
                    height: 100.h,
                  ), // Space for bottom bar - Responsive spacing
                ],
              ),
            ),
          ),
          // Bottom bar
          _BottomBar(
            price:
                exists
                    ? (existing.subTotalValue != 0
                        ? existing.subTotalValue
                        : existing.unitPriceValue * existing.quantity)
                    : currentPrice * _qty,
            exists: exists,
            quantity: exists ? existing.quantity : _qty,
            onAddToCart: () async {
              if (cart.isUpdating) return;
              // Build attributes array if weight is selected
              List<Map<String, dynamic>>? attributes;
              if (state.selectedWeightAttributeId != null &&
                  state.selectedWeightValueId != null) {
                attributes = [
                  {
                    'attributeId': state.selectedWeightAttributeId,
                    'attributeValue': state.selectedWeightValueId.toString(),
                  },
                ];
              }
              // Create a CategoryProduct-like object for cart
              final cartProduct = CategoryProduct(
                id: product.id,
                name: product.name,
                price: state.currentPrice,
                imageUrl:
                    product.pictureModels.isNotEmpty
                        ? product.pictureModels.first.imageUrl
                        : product.defaultPictureModel.imageUrl,
                shortDescription: product.shortDescription,
                sku: state.currentSku,
              );
              final success = await ref
                  .read(cartControllerProvider)
                  .addProduct(
                    cartProduct,
                    quantity: _qty,
                    attributes: attributes,
                    context: context,
                  );
              if (success && mounted) {
                _showItemAddedDialog(context);
              }
            },
            onIncrement: () async {
              if (cart.isUpdating) return;
              final cartProduct = CategoryProduct(
                id: product.id,
                name: product.name,
                price: state.currentPrice,
                imageUrl:
                    product.pictureModels.isNotEmpty
                        ? product.pictureModels.first.imageUrl
                        : product.defaultPictureModel.imageUrl,
                shortDescription: product.shortDescription,
                sku: state.currentSku,
              );
              await ref
                  .read(cartControllerProvider)
                  .incrementProduct(cartProduct, context: context);
            },
            onDecrement: () async {
              if (cart.isUpdating) return;
              final cartProduct = CategoryProduct(
                id: product.id,
                name: product.name,
                price: state.currentPrice,
                imageUrl:
                    product.pictureModels.isNotEmpty
                        ? product.pictureModels.first.imageUrl
                        : product.defaultPictureModel.imageUrl,
                shortDescription: product.shortDescription,
                sku: state.currentSku,
              );
              await ref
                  .read(cartControllerProvider)
                  .decrementProduct(cartProduct, context: context);
            },
          ),
        ],
      ),
    );
  }
}

class _ProductHero extends StatelessWidget {
  const _ProductHero({
    required this.pictureModels,
    required this.defaultPicture,
    required this.currentIndex,
    required this.onShare,
    required this.onPageChanged,
  });

  final List<PictureModel> pictureModels;
  final PictureModel defaultPicture;
  final int currentIndex;
  final VoidCallback onShare;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    // Get images from pictureModels
    final images =
        pictureModels
            .map((pic) {
              return pic.fullSizeImageUrl ?? pic.imageUrl;
            })
            .where((url) => url.isNotEmpty)
            .toList();

    // If no pictureModels, use defaultPicture
    if (images.isEmpty && defaultPicture.imageUrl.isNotEmpty) {
      images.add(defaultPicture.fullSizeImageUrl ?? defaultPicture.imageUrl);
    }

    // Only show indicators if there are multiple images
    final imageCount = images.length;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: AspectRatio(
            aspectRatio: 1,
            child:
                images.isEmpty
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
                                  colors: [
                                    Color(0xFFF7E3A0),
                                    Color(0xFFE2BE70),
                                  ],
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
                  margin: EdgeInsets.symmetric(
                    horizontal: 4.w,
                  ), // Responsive margin
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        index == currentIndex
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
  const _SpecificationsGrid({
    required this.productId,
    required this.weight,
    required this.purityType,
    this.weightAttribute,
    this.selectedWeightValueId,
    this.updatingWeight = false,
    this.onWeightChanged,
  });

  final int productId;
  final String? weight;
  final String? purityType;
  final ProductAttribute? weightAttribute;
  final int? selectedWeightValueId;
  final bool updatingWeight;
  final Future<void> Function(int)? onWeightChanged;

  @override
  Widget build(BuildContext context) {
    final productIdLabel = productId.toString();
    final weightLabel =
        (weight != null && weight!.isNotEmpty) ? weight! : 'N/A';
    // Extract karat from purityType (e.g., "Karat 21 (Gm)" -> "21K")
    String karatLabel = 'N/A';
    final purityTypeValue = purityType;
    if (purityTypeValue != null && purityTypeValue.isNotEmpty) {
      final karatMatch = RegExp(r'Karat\s+(\d+)').firstMatch(purityTypeValue);
      if (karatMatch != null) {
        karatLabel = '${karatMatch.group(1)}K';
      }
    }

    final labels = ['Product ID', 'Weight', 'Karat'];
    final values = [productIdLabel, weightLabel, karatLabel];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(labels.length, (index) {
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Label: 18px with auto-scaling
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: AyarTheme.body.copyWith(
                    fontSize: 18.sp,
                    color: Colors.white70,
                    height: 28 / 18, // line-height 28px
                  ),
                ),
                SizedBox(height: 6.h),
                // Value: 24px with auto-scaling
                if (labels[index] == 'Weight' &&
                    weightAttribute != null &&
                    weightAttribute!.values.length > 1 &&
                    onWeightChanged != null)
                  SizedBox(
                    height: 36.h,
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF404040),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: selectedWeightValueId,
                            isExpanded: true,
                            isDense: true,
                            alignment: Alignment.center,
                            dropdownColor: AyarTheme.surface,
                            iconSize: 16.sp,
                            style: AyarTheme.title.copyWith(
                              fontSize: 20.sp,
                              color: Colors.white,
                            ),
                            items:
                                weightAttribute!.values.map((value) {
                                  return DropdownMenuItem<int>(
                                    value: value.id,
                                    child: Text(
                                      value.name,
                                      style: AyarTheme.title.copyWith(
                                        fontSize: 20.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }).toList(),
                            onChanged:
                                updatingWeight
                                    ? null
                                    : (value) {
                                      if (value != null) {
                                        onWeightChanged!(value);
                                      }
                                    },
                            icon:
                                updatingWeight
                                    ? SizedBox(
                                      width: 18.sp,
                                      height: 18.sp,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AyarTheme.gold,
                                      ),
                                    )
                                    : Icon(
                                      Icons.arrow_drop_down,
                                      color: Colors.white,
                                      size: 16.sp,
                                    ),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 36.h,
                    child: Center(
                      child: Text(
                        values[index],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AyarTheme.title.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          height: 28 / 24, // line-height 28px
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _AvailableAtSection extends StatelessWidget {
  const _AvailableAtSection({required this.pickupPoints});

  final List<PickupPoint> pickupPoints;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available at',
          style: AyarTheme.title.copyWith(
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 16.h),
        ...pickupPoints.map(
          (point) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              children: [
                Icon(Icons.location_on, color: AyarTheme.gold, size: 24.sp),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    point.name,
                    style: AyarTheme.body.copyWith(
                      fontSize: 20.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // TODO: Open location/map
                  },
                  child: Text(
                    'Click Here for Location',
                    style: AyarTheme.body.copyWith(
                      fontSize: 18.sp,
                      color: AyarTheme.gold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductQuantityControl extends StatefulWidget {
  const _ProductQuantityControl({
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
  });

  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  State<_ProductQuantityControl> createState() =>
      _ProductQuantityControlState();
}

class _ProductQuantityControlState extends State<_ProductQuantityControl>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isPlusSelected = true; // Default to plus button

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    // Start with plus button selected
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleIncrement() {
    if (!_isPlusSelected) {
      setState(() => _isPlusSelected = true);
      _animationController.reset();
      _animationController.forward();
    }
    widget.onIncrement?.call();
  }

  void _handleDecrement() {
    if (_isPlusSelected) {
      setState(() => _isPlusSelected = false);
      _animationController.reset();
      _animationController.forward();
    }
    widget.onDecrement?.call();
  }

  @override
  Widget build(BuildContext context) {
    // Container color changes based on quantity
    // When qty = 1: Light gray background
    // When qty > 1: Dark gray background
    final containerColor =
        widget.quantity == 1
            ? Colors.white.withOpacity(0.12) // Lighter gray when qty = 1
            : AyarTheme.surface.withOpacity(0.9); // Darker gray when qty > 1

    return Container(
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(21), // Rounded rectangle
        border: Border.all(
          color: Colors.white.withOpacity(0.15), // Subtle outline
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.remove,
            onTap: _handleDecrement,
            quantity: widget.quantity,
            isMinus: true,
            isSelected: !_isPlusSelected,
            animation: _animation,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              widget.quantity.toString(),
              style: TextStyle(
                fontFamily: AyarTheme.primaryFontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: _handleIncrement,
            quantity: widget.quantity,
            isMinus: false,
            isSelected: _isPlusSelected,
            animation: _animation,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.quantity,
    required this.isMinus,
    required this.isSelected,
    required this.animation,
    this.onTap,
  });

  final IconData icon;
  final int quantity;
  final bool isMinus; // true for minus button, false for plus button
  final bool isSelected; // Whether this button has the white circle
  final Animation<double> animation; // Animation for the white circle
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Plus button: green icon, minus button: red icon
    final iconColor = isMinus ? Colors.red : Colors.green;

    // Colored outline circle around the icon (empty circle)
    final outlineColor = isMinus ? Colors.red : Colors.green;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          // Scale animation for the white circle when it moves
          final animatedScale =
              isSelected
                  ? (0.8 + (animation.value * 0.2)) // Scale from 0.8 to 1.0
                  : (1.0 - (animation.value * 0.2)); // Scale from 1.0 to 0.8

          return Stack(
            alignment: Alignment.center,
            children: [
              // Colored outline circle (always visible)
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: outlineColor, width: 1.5),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              // White filled circle (animated, only on selected button)
              if (isSelected)
                Transform.scale(
                  scale: animatedScale,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 16, color: iconColor),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ItemAddedDialog extends StatefulWidget {
  const _ItemAddedDialog();

  @override
  State<_ItemAddedDialog> createState() => _ItemAddedDialogState();
}

class _ItemAddedDialogState extends State<_ItemAddedDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.0), // Start from bottom
      end: Offset.zero, // End at center
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    // Auto dismiss after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Semi-transparent background
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                _controller.reverse().then((_) {
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                });
              },
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // Animated dialog content
          Center(
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 40.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 20.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon
                      Image.asset(
                        'assets/icons/item_added_tick.png',
                        width: 40.w,
                        height: 40.h,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 40.w,
                            height: 40.h,
                            decoration: BoxDecoration(
                              color: AyarTheme.gold.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle,
                              color: AyarTheme.gold,
                              size: 24.w,
                            ),
                          );
                        },
                      ),
                      SizedBox(width: 12.w),
                      // Text
                      Text(
                        'Item added to cart.',
                        style: TextStyle(
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.price,
    required this.exists,
    required this.quantity,
    required this.onAddToCart,
    required this.onIncrement,
    required this.onDecrement,
  });

  final double price;
  final bool exists;
  final int quantity;
  final VoidCallback onAddToCart;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        color: const Color(0xFF404040),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            // color is already set in parent box decoration
          ),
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
                        fontSize: 20.sp,
                        color: Colors.white70,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                        height: 28 / 18,
                      ),
                    ),

                    Text(
                      '${price.toStringAsFixed(3)} KWD',
                      style: AyarTheme.title.copyWith(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (exists)
                _ProductQuantityControl(
                  quantity: quantity,
                  onIncrement: onIncrement,
                  onDecrement: onDecrement,
                )
              else
                AyarButton(
                  label: 'Add to Cart',
                  onPressed: onAddToCart,
                  expanded: false,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
