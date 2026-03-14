import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/home/repository/home_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class QuickBuyCategoryCard extends ConsumerStatefulWidget {
  const QuickBuyCategoryCard({super.key, required this.item});

  final QuickBuyItem item;

  @override
  ConsumerState<QuickBuyCategoryCard> createState() =>
      _QuickBuyCategoryCardState();
}

class _QuickBuyCategoryCardState extends ConsumerState<QuickBuyCategoryCard> {
  static const double _padding = 8;

  int _currentIndex = 0;
  bool _isUpdating = false;
  bool _isBuyNowLoading = false;

  void _showItemAddedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => const _ItemAddedDialog(),
    );
  }

  Widget _buildImage(CategoryProduct? currentProduct) {
    final imageUrl =
        (currentProduct != null && currentProduct.imageUrl.isNotEmpty)
            ? currentProduct.imageUrl
            : widget.item.thumbnailUrl;

    if (imageUrl.isEmpty) {
      return Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
        size: 16.w, // Responsive icon size
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(6.r), // Responsive radius
      child: Image.network(
        imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return Center(
            child: SizedBox(
              width: 10.w, // Responsive width
              height: 85.h, // Responsive height
              child: CircularProgressIndicator(
                strokeWidth: 1.5.w, // Responsive stroke width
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

  Future<void> _handleAddOrIncrement(CategoryProduct product) async {
    if (!mounted) return;
    setState(() => _isUpdating = true);
    final ctrl = ref.read(cartControllerProvider);
    final qty = ctrl.quantityForProduct(product.id);
    final ok =
        qty == 0
            ? await ctrl.addProductAndAwait(
              product,
              quantity: 1,
              context: context,
            )
            : await ctrl.incrementProductAndAwait(product, context: context);
    if (!mounted) return;
    setState(() => _isUpdating = false);
    if (ok && qty == 0) _showItemAddedDialog(context);
    if (!ok) {
      final msg =
          ref.read(cartControllerProvider).errorMessage ??
          'Failed to add to cart';
      await showApiErrorDialog(
        context,
        title: 'Cannot add to cart',
        message: msg,
      );
    }
  }

  Future<void> _handleDecrement(CategoryProduct product) async {
    if (!mounted) return;
    setState(() => _isUpdating = true);
    final ok = await ref
        .read(cartControllerProvider)
        .decrementProductAndAwait(product, context: context);
    if (!mounted) return;
    setState(() => _isUpdating = false);
    if (!ok) {
      final msg =
          ref.read(cartControllerProvider).errorMessage ??
          'Failed to update quantity';
      await showApiErrorDialog(
        context,
        title: 'Cannot update cart',
        message: msg,
      );
    }
  }

  Future<void> _handleBuyNow(CategoryProduct product) async {
    if (!mounted) return;
    setState(() {
      _isUpdating = true;
      _isBuyNowLoading = true;
    });
    final ok = await ref
        .read(cartControllerProvider)
        .addProductAndAwait(product, quantity: 1, context: context);
    if (!mounted) return;
    setState(() {
      _isUpdating = false;
      _isBuyNowLoading = false;
    });
    if (ok) _showItemAddedDialog(context);
    if (!ok) {
      final msg =
          ref.read(cartControllerProvider).errorMessage ??
          'Failed to add to cart';
      await showApiErrorDialog(
        context,
        title: 'Cannot add to cart',
        message: msg,
      );
    }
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
        borderRadius: BorderRadius.circular(24.r), // Responsive radius
      ),
      padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 16.w, bottom: 10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Weight & Brand with Arrows
          Expanded(
            child: Row(
              children: [
                // Left Arrow
                InkWell(
                  onTap:
                      () {
                        if (products.isEmpty) return;
                        setState(() {
                          _currentIndex =
                              (_currentIndex - 1 + products.length) %
                              products.length;
                        });
                      },
                  child: Padding(
                    padding: EdgeInsets.only(left: 2.w,right: 6.w),
                    child: SvgPicture.asset(
                      'assets/icons/quick_buy_left_arrow.svg',
                      width: 16.w,
                      height: 16.w,
                      fit: BoxFit.contain,
                      colorFilter: const ColorFilter.mode(
                        Colors.white70,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),

                // Content
                Expanded(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Text Info (Left side)
                        Expanded(
                          child: Align(
                            alignment: Alignment.center,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.item.label,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: AyarTheme.primaryFontFamily,
                                      color: const Color(0xFFFFFFFF),
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.w700,
                                      height: 1.0,
                                      letterSpacing: 0,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 8.h),
                                  Center(
                                    child: Image.asset(
                                      'assets/icons/divider_cards.png',
                                      height: 4.h,
                                      width: double.infinity,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: (currentProduct?.name.isNotEmpty == true
                                                    ? currentProduct!.name
                                                    : widget.item.brand) +
                                                ' ',
                                            style: TextStyle(
                                              fontFamily: AyarTheme.primaryFontFamily,
                                              color: const Color(0xFFFFFFFF),
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              height: 1.0,
                                              letterSpacing: 0,
                                            ),
                                          ),
                                          if (currentProduct != null) ...[
                                            TextSpan(
                                              text: currentProduct!
                                                  .price
                                                  .toStringAsFixed(3),
                                              style: TextStyle(
                                                fontFamily:
                                                    AyarTheme.primaryFontFamily,
                                                color: const Color(0xFFFFFFFF),
                                                fontSize: 19.sp, // numeric part
                                                fontWeight: FontWeight.w700,
                                                height: 1.0,
                                                letterSpacing: 0,
                                              ),
                                            ),
                                            TextSpan(
                                              text: ' KD',
                                              style: TextStyle(
                                                fontFamily:
                                                    AyarTheme.primaryFontFamily,
                                                color: const Color(0xFFFFFFFF),
                                                fontSize: 14.sp, // unit smaller
                                                fontWeight: FontWeight.w700,
                                                height: 1.0,
                                                letterSpacing: 0,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        // Image (Right side - reduced height)
                        if (products.isNotEmpty ||
                            widget.item.thumbnailUrl.isNotEmpty)
                          Container(
                            width: 60.w,
                            height: 100.h,
                            margin: EdgeInsets.only(left: 4.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF9DD),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: const Color(0xFFFBE896),
                                width: 1.w,
                              ),
                            ),
                            padding: EdgeInsets.all(1.w),
                            child: _buildImage(currentProduct),
                          ),
                      ],
                    ),
                ),

                // Right Arrow
                InkWell(
                  onTap:
                      () {
                        if (products.isEmpty) return;
                        setState(() {
                          _currentIndex =
                              (_currentIndex + 1) % products.length;
                        });
                      },
                  child: Padding(
                    padding: EdgeInsets.only(left: 6.w,right: 2.w),
                    child: SvgPicture.asset(
                      'assets/icons/quick_buy_right_arrow.svg',
                      width: 16.w,
                      height: 16.w,
                      fit: BoxFit.contain,
                      colorFilter: const ColorFilter.mode(
                        Colors.white70,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 1.h),
          if (products.isNotEmpty)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: List.generate(products.length, (index) {
                  final isActive = index == _currentIndex;
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 8),
                    width: isActive ? 8.w : 6.w, // Responsive width
                    height: isActive ? 8.h : 6.h, // Responsive height
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? AyarTheme.gold : Colors.white24,
                    ),
                  );
                }),
              ),
            ),
          SizedBox(height: 1.h),
          // Action area: cart + buy-now or quantity stepper
          Row(
            children: [
              // Cart Button with optional tick
              SizedBox(
                height: 40.h, // Reduced and consistent height
                width: 40.w,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 40.h,
                      width: 40.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE896),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: IconButton(
                        onPressed:
                            currentProduct != null && !_isUpdating
                                ? () {
                                  final product =
                                      products.isNotEmpty
                                          ? products[_currentIndex %
                                              products.length]
                                          : null;
                                  if (product == null) return;
                                  _handleAddOrIncrement(product);
                                }
                                : null,
                        icon: Icon(
                          Icons.shopping_cart_outlined,
                          color: AyarTheme.charcoal,
                          size: 22.w,
                        ),
                        constraints: BoxConstraints(
                          minWidth: 40.h,
                          minHeight: 40.h,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    if (currentQuantity > 0)
                      Positioned(
                        right: -2.w, // Responsive offset
                        top: -2.h, // Responsive offset
                        child: Container(
                          width: 16.w, // Responsive width
                          height: 16.h, // Responsive height
                          decoration: const BoxDecoration(
                            color: AyarTheme.charcoal,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.check,
                              size: 12.w, // Responsive icon size
                              color: AyarTheme.gold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: _padding),
              // Right side: Buy Now (when empty) or quantity controls (when added)
              Expanded(
                child:
                    currentQuantity == 0
                        ? SizedBox(
                          height: 40.h,
                          child: OutlinedButton(
                            onPressed:
                                currentProduct != null && !_isUpdating
                                    ? () async {
                                      final product =
                                          products.isNotEmpty
                                              ? products[_currentIndex %
                                                  products.length]
                                              : null;
                                      if (product == null) return;
                                      await _handleBuyNow(product);
                                    }
                                    : null,
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size(0, 32.h),
                              side: BorderSide(
                                color: const Color(0xFFFBE896),
                                width: 1.w,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 0),
                              foregroundColor: Colors.white,
                            ),
                            child:
                                _isBuyNowLoading
                                    ? SizedBox(
                                      width: 24.w,
                                      height: 24.h,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AyarTheme.gold,
                                      ),
                                    )
                                    : Text(
                                      'Buy Now',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: AyarTheme.primaryFontFamily,
                                        fontSize: 26.sp,
                                        fontWeight: FontWeight.w700,
                                        height: 1.0,
                                        letterSpacing: 0,
                                        color: const Color(0xFFFFFFFF),
                                      ),
                                    ),
                          ),
                        )
                        : Container(
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4A4A4A),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: const Color(0xFFA0A0A0),
                              width: 1.w,
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          child: Row(
                            children: [
                              _QuickQtyButton(
                                icon: Icons.remove,
                                isMinus: true,
                                onTap:
                                    _isUpdating
                                        ? null
                                        : () {
                                          final product =
                                              products.isNotEmpty
                                                  ? products[_currentIndex %
                                                      products.length]
                                                  : null;
                                          if (product == null) return;
                                          _handleDecrement(product);
                                        },
                              ),
                              Expanded(
                                child: Center(
                                  child:
                                      _isUpdating
                                          ? SizedBox(
                                            width: 20.w,
                                            height: 20.h,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AyarTheme.gold,
                                            ),
                                          )
                                          : Text(
                                            '$currentQuantity',
                                            style: TextStyle(
                                              fontFamily:
                                                  AyarTheme.primaryFontFamily,
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              height: 1.0,
                                              letterSpacing: 0,
                                            ),
                                          ),
                                ),
                              ),
                              _QuickQtyButton(
                                icon: Icons.add,
                                isMinus: false,
                                onTap:
                                    _isUpdating
                                        ? null
                                        : () {
                                          final product =
                                              products.isNotEmpty
                                                  ? products[_currentIndex %
                                                      products.length]
                                                  : null;
                                          if (product == null) return;
                                          _handleAddOrIncrement(product);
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
                          fontSize: 26,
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

class _QuickQtyButton extends StatelessWidget {
  const _QuickQtyButton({required this.icon, this.onTap, this.isMinus = false});

  final IconData icon;
  final VoidCallback? onTap;
  final bool isMinus;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28.w,
      height: 28.h,
      child: Material(
        color: isMinus ? const Color(0xFF696969) : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            decoration:
                isMinus
                    ? null
                    : BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AyarTheme.gold,
                        width: 1.w,
                      ), // Responsive border width
                    ),
            child: Center(
              child: Icon(
                icon,
                size: 16.w, // Responsive icon size
                color: isMinus ? Colors.white : AyarTheme.gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
