import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:ayar_app/features/collection/repository/checkout_repository.dart';
import 'package:ayar_app/features/collection/view/screens/checkout_payment_webview_screen.dart';
import 'package:ayar_app/features/collection/view/screens/delivery_screen.dart';
import 'package:ayar_app/features/collection/view/screens/order_placed_screen.dart';
import 'package:ayar_app/features/collection/view/screens/payment_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/checkout_stepper.dart';
import 'package:ayar_app/features/main_screen/controller/main_navigation_controller.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  late final PageController _controller;
  final GlobalKey<PaymentViewState> _paymentViewKey =
      GlobalKey<PaymentViewState>();
  int _currentStep = 0;
  bool _isProcessing = false;
  int? _orderId;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    // Note: GetCheckout is called in DeliveryView._loadBillingAddresses()
    // No need to call it here to avoid duplicate API calls
  }

  // Method to handle payment completion from WebView
  void handlePaymentSuccess(int orderId) {
    if (!mounted) {
      debugPrint('[CHECKOUT] ⚠️  handlePaymentSuccess called but not mounted');
      return;
    }
    debugPrint(
      '[CHECKOUT] 🎯 handlePaymentSuccess called with Order ID: $orderId',
    );
    debugPrint(
      '[CHECKOUT] Current step before: $_currentStep, Order ID before: $_orderId',
    );

    setState(() {
      _orderId = orderId;
      _currentStep = 2;
    });

    debugPrint('[CHECKOUT] Updated step: $_currentStep, Order ID: $_orderId');

    // Navigate to page 2 (Order Placed)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) {
        debugPrint('[CHECKOUT] Animating to page 2 (Order Placed)');
        _controller.animateToPage(
          2,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      } else {
        debugPrint(
          '[CHECKOUT] ⚠️  Cannot animate - mounted: $mounted, hasClients: ${_controller.hasClients}',
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep >= 2) return;
    _controller.animateToPage(
      _currentStep + 1,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep = _currentStep + 1);
  }

  void _previousStep() {
    if (_currentStep == 2) {
      // If order is already placed, navigate to home instead of going back
      ref.read(mainNavigationControllerProvider.notifier).setIndex(0);
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (_currentStep <= 0) {
      Navigator.of(context).maybePop();
      return;
    }
    _controller.animateToPage(
      _currentStep - 1,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep = _currentStep - 1);
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Delivery';
    if (_currentStep == 1) title = 'Payment';
    if (_currentStep == 2) title = 'Order Placed';

    return WillPopScope(
      onWillPop: () async {
        if (_currentStep == 2) {
          // If on Order Placed screen, navigate to Home Tab
          // Set home tab index first
          ref.read(mainNavigationControllerProvider.notifier).setIndex(0);
          // Pop checkout screen and any screens above it (like cart) to return to main screen
          Navigator.of(context).popUntil((route) => route.isFirst);
          return false; // Prevent default back behavior
        }
        if (_currentStep > 0) {
          _previousStep();
          return false; // Prevent default back behavior
        }
        return true; // Allow default back behavior on first step
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: AyarTheme.charcoal,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // MainScreenAppBar - matches collection tab positioning exactly
                MainScreenAppBar(
                  onGoldTap: () => GoldGptBottomSheet.show(context),
                  onCartTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  ),
                ),
                // SubAppBar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SubAppBar(
                    onBack: _previousStep,
                    showFilter: false,
                    showCart: false,
                    centerContent: SubAppBarCenter(title: title),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: CheckoutStepper(activeStep: _currentStep),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: PageView(
                      controller: _controller,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged:
                          (index) => setState(() => _currentStep = index),
                      children: [
                        DeliveryView(
                          onNext: (selectedIndex) {
                            _handleDeliverySelection(selectedIndex);
                            _nextStep();
                          },
                        ),
                        PaymentView(
                          key: _paymentViewKey,
                          onSubmit: _handleSubmit,
                          submitLabel: 'Submit',
                        ),
                        // Order placed view - always present in PageView, shows loading if orderId not set
                        _orderId != null
                            ? OrderPlacedView(orderId: _orderId!)
                            : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const CircularProgressIndicator(
                                    color: AyarTheme.gold,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Processing order...',
                                    style: AyarTheme.body.copyWith(
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Loading overlay
          if (_isProcessing)
            Material(
              color: Colors.black.withOpacity(0.85),
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AyarTheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated loader with gold accent
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AyarTheme.gold.withOpacity(0.3),
                              width: 3,
                            ),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AyarTheme.gold,
                              strokeWidth: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Processing Payment',
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please wait while we process your order...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            decoration: TextDecoration.none,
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

  String _getUserFriendlyErrorMessage(Object error, {String? fallback}) {
    final fullError = error.toString();
    debugPrint('[CHECKOUT] Full error details: $fullError');
    if (error is ApiException) {
      final statusCode = error.statusCode;
      final message = error.message.toLowerCase();
      debugPrint(
        '[CHECKOUT] API Error - Status: $statusCode, Message: ${error.message}',
      );
      if (statusCode != null) {
        if (statusCode >= 500) {
          return 'Server error. Please try again later.';
        }
        if (statusCode == 401 || statusCode == 403) {
          return 'Authentication failed. Please login again.';
        }
        if (statusCode == 404) {
          return 'Resource not found. Please try again.';
        }
        if (statusCode == 400) {
          if (message.contains('maximum') && message.contains('limit')) {
            return error.message;
          }
          if (message.contains('transaction limit')) {
            return error.message;
          }
          if (message.contains('checkout amount limit')) {
            return error.message;
          }
          if (message.contains('payment method')) {
            return 'Please select a valid payment method.';
          }
          if (message.contains('shipping') || message.contains('delivery')) {
            return 'Please select a delivery method.';
          }
          if (message.contains('address') || message.contains('billing')) {
            return 'Please provide a valid address.';
          }
          return 'Invalid request. Please check your information and try again.';
        }
      }
      if (message.contains('network') ||
          message.contains('connection') ||
          message.contains('timeout')) {
        return 'Connection error. Please check your internet and try again.';
      }
      if (message.contains('maximum') ||
          message.contains('limit') ||
          message.contains('exceeded')) {
        return error.message;
      }
      return error.message;
    }
    if (error.toString().toLowerCase().contains('network') ||
        error.toString().toLowerCase().contains('connection') ||
        error.toString().toLowerCase().contains('timeout')) {
      return 'Connection error. Please check your internet and try again.';
    }
    return fallback ?? 'An error occurred. Please try again.';
  }

  Future<void> _handleDeliverySelection(int selectedIndex) async {
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final shippingMethods = await checkoutRepo.getShippingMethods();
      if (shippingMethods.shippingMethods != null &&
          shippingMethods.shippingMethods!.isNotEmpty) {
        debugPrint('Delivery method selected: index $selectedIndex');
      }
    } catch (e) {
      debugPrint('[CHECKOUT] Error validating delivery method: $e');
    }
  }

  Future<void> _handleSubmit() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);

      // Get selected payment method from payment view
      final paymentState = _paymentViewKey.currentState;
      final selectedMethod = paymentState?.selectedPaymentMethod;

      if (selectedMethod == null) {
        if (mounted) {
          await showApiErrorDialog(
            context,
            title: 'Payment Required',
            message: 'Please select a payment method',
          );
          setState(() => _isProcessing = false);
          return;
        }
      }

      // Prepare bank transfer download ID if needed
      int? bankTransferDownloadId;
      final isBankTransfer = _isBankTransferMethod(
        selectedMethod?.paymentMethodSystemName,
      );

      if (isBankTransfer) {
        if (paymentState != null) {
          bankTransferDownloadId = paymentState.bankTransferDownloadId;
        }

        if (bankTransferDownloadId == null || bankTransferDownloadId == 0) {
          if (mounted) {
            await showApiErrorDialog(
              context,
              title: 'Document Required',
              message: 'Please upload transaction proof before proceeding',
            );
            setState(() => _isProcessing = false);
            return;
          }
        }
      }

      // Get useRewardPoints from payment view (no need to call API again)
      final useRewardPoints = paymentState?.useRewardPoints ?? false;

      // Save payment method
      if (selectedMethod != null) {
        // For bank transfer, include downloadId if available, otherwise 0
        // For other payment methods, bankTransferDownloadId should be 0 or null
        final bankTransferIdForRequest =
            isBankTransfer ? (bankTransferDownloadId ?? 0) : 0;

        debugPrint('[CHECKOUT] Saving payment method:');
        debugPrint(
          '  - Payment Method: ${selectedMethod.paymentMethodSystemName}',
        );
        debugPrint('  - Use Reward Points: $useRewardPoints');
        debugPrint('  - Bank Transfer Download ID: $bankTransferIdForRequest');

        await checkoutRepo.savePaymentMethod(
          SavePaymentMethodRequestDto(
            paymentMethodSystemName: selectedMethod.paymentMethodSystemName,
            useRewardPoints: useRewardPoints,
            bankTransferDownloadId: bankTransferIdForRequest,
          ),
        );
      }

      // Confirm order
      final confirmResponse = await checkoutRepo.confirmOrder(
        const ConfirmOrderRequestDto(),
      );

      if (!mounted) return;

      if (confirmResponse.success) {
        final orderId = confirmResponse.orderId ?? 0;

        // Dynamic payment flow based on redirectUrl and payment method
        // 1. If no redirectUrl → direct payment (Wallet, Bank Transfer) → no WebView
        // 2. If redirectUrl is relative path (starts with /) → completion page → no WebView
        // 3. If redirectUrl is absolute URL (http/https) → external payment gateway → WebView
        final redirectUrl = confirmResponse.redirectUrl;
        final hasRedirectUrl = redirectUrl != null && redirectUrl.isNotEmpty;

        // Check if redirectUrl is absolute (external payment gateway) or relative (completion page)
        bool isAbsoluteUrl = false;
        bool isRelativePath = false;

        if (hasRedirectUrl) {
          isAbsoluteUrl =
              redirectUrl.startsWith('http://') ||
              redirectUrl.startsWith('https://');
          isRelativePath = redirectUrl.startsWith('/');
        }

        // Check payment method type for direct payments
        final isDirectPaymentMethod = _isDirectPaymentMethod(
          selectedMethod?.paymentMethodSystemName,
        );

        if (isDirectPaymentMethod || isRelativePath || !hasRedirectUrl) {
          // Direct payment flow (Wallet, Bank Transfer) or completion page
          // No WebView needed - order is already completed
          debugPrint(
            '[CHECKOUT] ✅ Direct payment/completion flow - No WebView needed',
          );
          debugPrint(
            '[CHECKOUT] Payment Method: ${selectedMethod?.paymentMethodSystemName}',
          );
          debugPrint('[CHECKOUT] Redirect URL: $redirectUrl');
          debugPrint('[CHECKOUT] Order ID: $orderId');

          await _handleDirectPaymentFlow(orderId);
        } else if (isAbsoluteUrl) {
          // Online payment gateway flow (external URL - e.g., Casheer, other gateways)
          await _handleOnlinePaymentFlow(redirectUrl, orderId);
        } else {
          // Fallback: if we have redirectUrl but it's malformed, treat as direct completion
          debugPrint(
            '[CHECKOUT] ⚠️  Malformed redirectUrl, treating as direct completion',
          );
          await _handleDirectPaymentFlow(orderId);
        }
      } else {
        final rawErrorMsg =
            confirmResponse.message ??
            (confirmResponse.errors?.isNotEmpty == true
                ? confirmResponse.errors!.join(', ')
                : 'Failed to place order');
        debugPrint(
          '[CHECKOUT] Order confirmation failed - Full error: $rawErrorMsg',
        );
        debugPrint('[CHECKOUT] Response errors: ${confirmResponse.errors}');

        if (mounted) {
          final userMsg = _getUserFriendlyErrorMessage(
            ApiException(rawErrorMsg),
            fallback: 'Failed to place order. Please try again.',
          );
          final isTransactionLimitError =
              rawErrorMsg.toLowerCase().contains('maximum transaction limit') ||
              rawErrorMsg.toLowerCase().contains(
                'maximum checkout amount limit',
              ) ||
              confirmResponse.errors?.any(
                    (e) =>
                        e.toLowerCase().contains('maximum transaction limit') ||
                        e.toLowerCase().contains(
                          'maximum checkout amount limit',
                        ),
                  ) ==
                  true;

          if (isTransactionLimitError) {
            await _showTransactionLimitAlert(context, userMsg);
          } else {
            await showApiErrorDialog(
              context,
              title: 'Order Failed',
              message: userMsg,
            );
          }
          setState(() => _isProcessing = false);
        }
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      debugPrint('[CHECKOUT] ApiException during checkout: ${e.toString()}');
      debugPrint(
        '[CHECKOUT] Status code: ${e.statusCode}, Message: ${e.message}',
      );
      final userMsg = _getUserFriendlyErrorMessage(
        e,
        fallback: 'Failed to place order. Please try again.',
      );
      final isTransactionLimitError =
          e.message.toLowerCase().contains('maximum transaction limit') ||
          e.message.toLowerCase().contains('maximum checkout amount limit');

      if (isTransactionLimitError) {
        await _showTransactionLimitAlert(context, userMsg);
      } else {
        await showApiErrorDialog(
          context,
          title: 'Order Failed',
          message: userMsg,
        );
      }
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    } catch (e, stackTrace) {
      debugPrint('[CHECKOUT] Unexpected error during checkout: $e');
      debugPrint('[CHECKOUT] Stack trace: $stackTrace');
      if (mounted) {
        final userMsg = _getUserFriendlyErrorMessage(
          e,
          fallback: 'An error occurred during checkout. Please try again.',
        );
        await showApiErrorDialog(context, title: 'Error', message: userMsg);
        setState(() => _isProcessing = false);
      }
    }
    // Note: _isProcessing is set to false in each error case above
    // For online payments, it's set to false before opening WebView
    // For direct payments, it's set to false in _handleDirectPaymentFlow
  }

  /// Check if payment method is Bank Transfer
  bool _isBankTransferMethod(String? paymentMethodSystemName) {
    if (paymentMethodSystemName == null) return false;
    return paymentMethodSystemName.toLowerCase().contains('banktransfer');
  }

  /// Check if payment method is a direct payment (no WebView needed)
  /// Direct payments: Wallet, Bank Transfer
  /// Online payments: Casheer, other external gateways
  bool _isDirectPaymentMethod(String? paymentMethodSystemName) {
    if (paymentMethodSystemName == null) return false;
    final methodName = paymentMethodSystemName.toLowerCase();
    return methodName.contains('wallet') || methodName.contains('banktransfer');
  }

  /// Handle online payment flow (payment gateways that require WebView)
  Future<void> _handleOnlinePaymentFlow(String redirectUrl, int orderId) async {
    debugPrint('[CHECKOUT] 🔄 Online payment flow - Opening WebView');
    debugPrint('[CHECKOUT] Payment URL: $redirectUrl');
    debugPrint('[CHECKOUT] Order ID: $orderId');

    if (!mounted) return;

    // Hide loader before opening WebView
    if (mounted) {
      setState(() => _isProcessing = false);
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => CheckoutPaymentWebViewScreen(
              paymentUrl: redirectUrl,
              orderId: orderId,
              onPaymentComplete: (
                success,
                trackingId,
                message,
                extractedOrderId,
              ) async {
                // WebView will close itself, we just handle the completion
                if (!mounted) return;

                if (success && extractedOrderId != null) {
                  // Payment successful - clear cart and navigate to order placed
                  debugPrint(
                    '[CHECKOUT] ✅ Payment successful - clearing cart and navigating to order placed',
                  );
                  try {
                    await ref.read(cartControllerProvider.notifier).clearCart();
                    debugPrint(
                      '[CHECKOUT] ✅ Cart cleared after successful online payment',
                    );
                  } catch (e) {
                    debugPrint('[CHECKOUT] ⚠️  Error clearing cart: $e');
                  }

                  // Refresh cart in background to ensure cart icon shows latest values (empty after clearCart)
                  ref.read(cartControllerProvider.notifier).loadCart();

                  // Small delay to ensure WebView is fully closed
                  await Future.delayed(const Duration(milliseconds: 300));

                  // Navigate to order placed step
                  if (mounted) {
                    debugPrint(
                      '[CHECKOUT] 🎯 Navigating to order placed step with Order ID: $extractedOrderId',
                    );
                    handlePaymentSuccess(extractedOrderId);
                  }
                } else {
                  // Payment cancelled or failed - DO NOT clear cart, send user back to home
                  debugPrint(
                    '[CHECKOUT] ⚠️  Payment cancelled or failed - cart NOT cleared, navigating to home',
                  );
                  debugPrint(
                    '[CHECKOUT] Success: $success, OrderId: $extractedOrderId, Message: $message',
                  );
                  // Refresh cart in background to ensure cart icon shows latest values
                  ref.read(cartControllerProvider.notifier).loadCart();
                  if (mounted) {
                    ref
                        .read(mainNavigationControllerProvider.notifier)
                        .setIndex(0);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                }
              },
            ),
      ),
    );
  }

  /// Handle direct payment flow (no WebView needed - e.g., Wallet, Bank Transfer)
  Future<void> _handleDirectPaymentFlow(int orderId) async {
    debugPrint('[CHECKOUT] ✅ Direct payment flow - No WebView needed');
    debugPrint('[CHECKOUT] Order ID: $orderId');

    if (orderId <= 0) {
      debugPrint('[CHECKOUT] ⚠️  Invalid order ID for direct payment flow');
      if (mounted) {
        await showApiErrorDialog(
          context,
          title: 'Order Failed',
          message: 'Order confirmation failed. Please try again.',
        );
        setState(() => _isProcessing = false);
      }
      return;
    }

    // Clear cart after successful order
    try {
      await ref.read(cartControllerProvider.notifier).clearCart();
      debugPrint('[CHECKOUT] ✅ Cart cleared after direct payment');
    } catch (e) {
      debugPrint('[CHECKOUT] ⚠️  Error clearing cart: $e');
    }

    // Refresh cart in background to ensure cart icon shows latest values (empty after clearCart)
    ref.read(cartControllerProvider.notifier).loadCart();

    // Hide loader before navigating to order placed
    if (mounted) {
      setState(() => _isProcessing = false);
    }

    // Navigate to order placed step
    if (mounted) {
      handlePaymentSuccess(orderId);
    }
  }

  Future<void> _showSuccessDialog(String orderId, {String? trackingId}) async {
    final rootContext = context;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Order Placed Successfully',
                  style: AyarTheme.title.copyWith(
                    color: AyarTheme.charcoal,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF6D5BF2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6D5BF2).withOpacity(0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.check, size: 38, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  'Order Id: $orderId',
                  style: AyarTheme.body.copyWith(
                    color: AyarTheme.charcoal,
                    fontSize: 14,
                  ),
                ),
                if (trackingId != null && trackingId.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Tracking Id: $trackingId',
                    style: AyarTheme.body.copyWith(
                      color: AyarTheme.charcoal,
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF6D5BF2)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      Navigator.of(
                        rootContext,
                      ).popUntil((route) => route.isFirst);
                    },
                    child: Text(
                      'Home',
                      style: AyarTheme.title.copyWith(
                        color: const Color(0xFF6D5BF2),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show transaction limit alert dialog (styled like other app dialogs)
  Future<void> _showTransactionLimitAlert(
    BuildContext context,
    String message,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AyarTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Transaction Limit',
            style: AyarTheme.title.copyWith(color: AyarTheme.textPrimary),
          ),
          content: Text(
            message,
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'OK',
                style: AyarTheme.body.copyWith(color: AyarTheme.gold),
              ),
            ),
          ],
        );
      },
    );
  }
}
