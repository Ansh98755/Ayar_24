import 'dart:convert';

import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/cart_models.dart';
import 'package:ayar_app/features/collection/view/screens/checkout_screen.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/kyc/controller/kyc_status_provider.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartControllerProvider).ensureLoaded();
    });
  }

  Future<void> _showVerificationRequiredDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AyarTheme.charcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Verification Required',
            style: AyarTheme.title.copyWith(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To proceed with checkout, you need to complete Tier 1 and Tier 2 verification.',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize:
                      21.sp, // Increased from 14 to 16.sp for better visibility
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please complete your verification in the Profile section to continue.',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize:
                      21.sp, // Increased from 14 to 16.sp for better visibility
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'OK',
                style: AyarTheme.body.copyWith(
                  color: AyarTheme.gold,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleCheckout() async {
    debugPrint('[CART] ========== Complete Order Button Clicked ==========');

    // Check if user is logged in
    final session = ref.read(appSessionControllerProvider);
    if (session.valueOrNull?.loggedIn != true) {
      debugPrint('[CART] User not logged in - showing error');
      showApiErrorDialog(
        context,
        message: 'Please login to proceed with checkout.',
      );
      return;
    }

    debugPrint(
      '[CART] User is logged in - checking KYC verification status via GetKYCStatus API',
    );

    // Fetch real-time KYC status using GetKYCStatus API
    try {
      final kycStatus = await ref.read(kycStatusProvider.future);

      if (kycStatus == null) {
        debugPrint(
          '[CART] KYC status API returned null - showing verification required dialog',
        );
        _showVerificationRequiredDialog();
        return;
      }

      final tier1Verified = kycStatus.tier1Verified;
      final tier2Verified = kycStatus.tier2Verified;
      final isVerified = tier1Verified && tier2Verified;

      debugPrint('[CART] KYC Verification Status (from GetKYCStatus API):');
      debugPrint('[CART]   Tier 1 Verified: $tier1Verified');
      debugPrint('[CART]   Tier 2 Verified: $tier2Verified');
      debugPrint('[CART]   Tier 3 Requested: ${kycStatus.tier3Requested}');
      debugPrint('[CART]   Tier 3 Approved: ${kycStatus.tier3Approved}');
      debugPrint('[CART]   User Verified (Tier1 & Tier2): $isVerified');

      if (!isVerified) {
        debugPrint(
          '[CART] KYC verification failed - showing verification required dialog',
        );
        _showVerificationRequiredDialog();
        return;
      }

      debugPrint('[CART] KYC verification passed - proceeding to checkout');
      debugPrint('[CART] ===================================================');

      // Proceed to checkout
      if (mounted) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
      }
    } catch (e) {
      debugPrint('[CART] Error checking KYC status: $e');
      debugPrint('[CART] Showing verification required dialog as fallback');
      _showVerificationRequiredDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CartController>(cartControllerProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage && mounted) {
        showApiErrorDialog(context, message: message);
      }
    });
    // When 15s app bar price refresh completes, refresh cart in background
    ref.listen<int>(refreshCountdownProvider, (previous, next) {
      if (previous == null) return;
      if (next == AyarSizes.refreshCountdownSecs && previous != next) {
        ref.read(cartControllerProvider).loadCart();
      }
    });
    final cart = ref.watch(cartControllerProvider);
    final items = cart.items;
    final isLoading = cart.isLoading && !cart.initialized;
    final updatingCartItemId = cart.updatingCartItemId;

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AyarTheme.gold)),
      );
    }

    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: Column(
        children: [
          // MainScreenAppBar - matches collection tab positioning exactly
          MainScreenAppBar(
            countdownSeconds: ref.watch(refreshCountdownProvider),
            onGoldTap: () => GoldGptBottomSheet.show(context),
            onBellTap: () => NotificationLauncher.open(context),
          ),
          // SubAppBar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: const SubAppBar(
              showFilter: false,
              showCart: false,
              centerContent: SubAppBarCenter(title: 'My Cart'),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child:
                  items.isEmpty
                      ? Center(
                        child: Text(
                          'Your cart is empty.',
                          style: AyarTheme.body.copyWith(
                            color: AyarTheme.textPrimary,
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: items.length,
                        separatorBuilder:
                            (_, __) => Divider(
                              color: Colors.white.withOpacity(0.1),
                              height: 1,
                              thickness: 1,
                            ),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final isThisItemUpdating =
                              updatingCartItemId != null &&
                              updatingCartItemId == item.id;
                          return _CartItemTile(
                            item: item,
                            loading: isThisItemUpdating,
                            onIncrement:
                                updatingCartItemId != null
                                    ? null
                                    : () async {
                                      final ctrl = ref.read(
                                        cartControllerProvider,
                                      );
                                      final ok = await ctrl
                                          .updateQuantityAndAwait(
                                            item.id,
                                            item.quantity + 1,
                                            context: context,
                                          );
                                      if (!mounted) return;
                                      if (!ok) {
                                        final msg =
                                            ref
                                                .read(cartControllerProvider)
                                                .errorMessage ??
                                            'Failed to update quantity';
                                        await showApiErrorDialog(
                                          context,
                                          title: 'Cannot update cart',
                                          message: msg,
                                        );
                                      }
                                    },
                            onDecrement:
                                updatingCartItemId != null
                                    ? null
                                    : () async {
                                      final ctrl = ref.read(
                                        cartControllerProvider,
                                      );
                                      final nextQty = item.quantity - 1;
                                      final ok =
                                          nextQty <= 0
                                              ? await ctrl.removeItemAndAwait(
                                                item.id,
                                                context: context,
                                              )
                                              : await ctrl
                                                  .updateQuantityAndAwait(
                                                    item.id,
                                                    nextQty,
                                                    context: context,
                                                  );
                                      if (!mounted) return;
                                      if (!ok) {
                                        final msg =
                                            ref
                                                .read(cartControllerProvider)
                                                .errorMessage ??
                                            'Failed to update quantity';
                                        await showApiErrorDialog(
                                          context,
                                          title: 'Cannot update cart',
                                          message: msg,
                                        );
                                      }
                                    },
                            onRemove:
                                updatingCartItemId != null
                                    ? null
                                    : () async {
                                      final ctrl = ref.read(
                                        cartControllerProvider,
                                      );
                                      final ok = await ctrl.removeItemAndAwait(
                                        item.id,
                                        context: context,
                                      );
                                      if (!mounted) return;
                                      if (!ok) {
                                        final msg =
                                            ref
                                                .read(cartControllerProvider)
                                                .errorMessage ??
                                            'Failed to remove item';
                                        await showApiErrorDialog(
                                          context,
                                          title: 'Cannot update cart',
                                          message: msg,
                                        );
                                      }
                                    },
                          );
                        },
                      ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _CartSummary(
              subtotalLabel: cart.subtotalLabel,
              subtotalValue: cart.subtotalValue,
              totalItems: cart.totalItems,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: AyarButton(
              label: 'Complete Order >>>',
              onPressed: cart.isEmpty ? null : _handleCheckout,
              loading: false,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    this.loading = false,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
  });

  final bool loading;

  final CartItemModel item;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;

  // Extract weight from response - prefer direct weight field, fallback to attributeInfo
  String? _extractWeight() {
    // First try direct weight field from API response
    if (item.weight != null && item.weight!.isNotEmpty) {
      return item.weight!.trim();
    }

    // Fallback: try to parse weight from attributeInfo if available
    if (item.attributeInfo == null || item.attributeInfo!.isEmpty) {
      return null;
    }
    // Try to parse weight from attributeInfo (format may vary)
    // Look for patterns like "Weight: 24.65 Gm" or "24.65 Gm" or "30.22Gm"
    final weightPattern = RegExp(
      r'(\d+\.?\d*)\s*(?:Gm|gm|G|g|gram|grams)',
      caseSensitive: false,
    );
    final match = weightPattern.firstMatch(item.attributeInfo!);
    if (match != null) {
      return '${match.group(1)} Gm';
    }
    return null;
  }

  // Extract karat from attributeInfo if available
  String? _extractKarat() {
    if (item.attributeInfo == null || item.attributeInfo!.isEmpty) {
      return null;
    }
    // Try to parse karat from attributeInfo
    // Look for patterns like "18K", "24K", "Karat: 18K", etc.
    final karatPattern = RegExp(r'(\d+)\s*K', caseSensitive: false);
    final match = karatPattern.firstMatch(item.attributeInfo!);
    if (match != null) {
      return '${match.group(1)}K';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final weight = _extractWeight();
    final karat = _extractKarat();
    final productId = item.productId.toString();

    // Product name with karat if available (e.g., "Pearl Bangles | 18K")
    final productNameWithKarat =
        karat != null ? '${item.productName} | $karat' : item.productName;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image on the left - takes full available height
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 125,
                color: Colors.white.withOpacity(0.08),
                child:
                    (item.pictureUrl?.isNotEmpty ?? false)
                        ? Image.network(
                          item.pictureUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return const Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                            );
                          },
                        )
                        : const Icon(Icons.auto_awesome, color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            // Product details - fits within available height
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Product name with karat in single line (e.g., "Pearl Bangles | 18K")
                  Text(
                    productNameWithKarat,
                    style: TextStyle(
                      fontFamily: AyarTheme.primaryFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w700, // Bold as per Figma
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Product ID and Weight are displayed in a row, with each being a column (label/value vertically stacked)
                  Row(
                    children: [
                      // Product ID Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SKU',
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white70,
                                height: 1.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.sku ?? '',
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Weight Column (only if weight is not null)
                      if (weight != null) ...[
                        SizedBox(width: 2), // Reduced from 5 to 2
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weight',
                                style: TextStyle(
                                  fontFamily: AyarTheme.primaryFontFamily,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white70,
                                  height: 1.0,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                weight,
                                style: TextStyle(
                                  fontFamily: AyarTheme.primaryFontFamily,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  height: 1.0,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Amount in yellow with quantity counter on the same row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Amount in yellow
                      Text(
                        item.unitPrice != null
                            ? formatCurrencyForLanguage(context, item.unitPrice)
                            : '${item.unitPriceValue.toStringAsFixed(3)} KWD',
                        style: TextStyle(
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AyarTheme.gold,
                        ),
                      ),
                      // Quantity counter on the right
                      _CartQuantityControl(
                        quantity: item.quantity,
                        loading: loading,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartQuantityControl extends StatefulWidget {
  const _CartQuantityControl({
    required this.quantity,
    this.loading = false,
    this.onIncrement,
    this.onDecrement,
  });

  final int quantity;
  final bool loading;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  State<_CartQuantityControl> createState() => _CartQuantityControlState();
}

class _CartQuantityControlState extends State<_CartQuantityControl>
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
            onTap: widget.loading ? null : _handleDecrement,
            quantity: widget.quantity,
            isMinus: true,
            isSelected: !_isPlusSelected,
            animation: _animation,
          ),
          SizedBox(
            width: 36,
            child:
                widget.loading
                    ? Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AyarTheme.gold,
                        ),
                      ),
                    )
                    : Padding(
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
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: widget.loading ? null : _handleIncrement,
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

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.subtotalLabel,
    required this.subtotalValue,
    required this.totalItems,
  });

  final String subtotalLabel;
  final double subtotalValue;
  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          _SummaryRow(
            title: 'Total item price',
            value:
                subtotalLabel.isNotEmpty
                    ? formatCurrencyForLanguage(context, subtotalLabel)
                    : '${subtotalValue.toStringAsFixed(3)} KWD',
            highlight: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.highlight = false,
  });

  final String title;
  final String value;
  final String? subtitle;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    highlight
                        ? AyarTheme.title
                        : AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 20,
                        ),
              ),
              if (subtitle != null) Text(subtitle!, style: AyarTheme.hint),
            ],
          ),
        ),
        Text(
          value,
          style:
              highlight
                  ? AyarTheme.title.copyWith(
                    color: AyarTheme.gold,
                    fontSize: 32,
                  )
                  : AyarTheme.body.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
