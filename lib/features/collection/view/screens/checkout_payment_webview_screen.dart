import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/profile/repository/order_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CheckoutPaymentWebViewScreen extends ConsumerStatefulWidget {
  const CheckoutPaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.orderId,
    required this.onPaymentComplete,
  });

  final String paymentUrl;
  final int orderId;
  final Function(
    bool success,
    String? trackingId,
    String? message,
    int? orderId,
  )
  onPaymentComplete;

  @override
  ConsumerState<CheckoutPaymentWebViewScreen> createState() =>
      _CheckoutPaymentWebViewScreenState();
}

class _CheckoutPaymentWebViewScreenState
    extends ConsumerState<CheckoutPaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasCompleted = false;
  int? _extractedOrderId;
  int _navigationCount = 0;
  DateTime? _pageStartTime;
  final List<String> _navigationHistory = [];

  @override
  void initState() {
    super.initState();
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [CHECKOUT PAYMENT] 🚀 INITIALIZING PAYMENT WEBVIEW');
    debugPrint('║ Initialization Time: ${DateTime.now().toIso8601String()}');
    debugPrint('║ Payment URL: ${widget.paymentUrl}');
    debugPrint('║ Order ID: ${widget.orderId}');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    _initializeWebView();
  }

  void _initializeWebView() {
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.white)
          ..enableZoom(false)
          ..setUserAgent(
            'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.0 Mobile/15E148 Safari/604.1',
          )
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (request) {
                _navigationCount++;
                _logNavigationRequest(request, _navigationCount);
                _handleUrlNavigation(request.url);
                return NavigationDecision.navigate;
              },
              onPageFinished: (url) {
                _logPageFinished(url);
                if (mounted) {
                  setState(() {
                    _isLoading = false;
                  });
                }
                _handleUrlNavigation(url);
              },
              onPageStarted: (url) {
                _pageStartTime = DateTime.now();
                _logPageStarted(url);
                if (mounted) {
                  setState(() {
                    _isLoading = true;
                  });
                }
                _handleUrlNavigation(url);
              },
              onProgress: (progress) {
                if (kDebugMode && (progress % 10 == 0 || progress == 100)) {
                  _logLoadingProgress(progress);
                }
              },
              onWebResourceError: (error) {
                _logWebResourceError(error);
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.paymentUrl));

    debugPrint('[CHECKOUT PAYMENT] ✅ WebView initialized and loading started');
  }

  void _logNavigationRequest(NavigationRequest request, int count) {
    try {
      final uri = Uri.tryParse(request.url);
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [CHECKOUT PAYMENT] 📍 NAVIGATION REQUEST #$count');
      debugPrint('║ Time: ${DateTime.now().toIso8601String()}');
      debugPrint('║ URL: ${request.url}');
      if (uri != null) {
        debugPrint('║ Scheme: ${uri.scheme}');
        debugPrint('║ Host: ${uri.host}');
        debugPrint('║ Path: ${uri.path}');
        if (uri.pathSegments.isNotEmpty) {
          debugPrint('║ Path Segments: ${uri.pathSegments.join(" / ")}');
        }
        if (uri.queryParameters.isNotEmpty) {
          debugPrint('║ Query Parameters:');
          uri.queryParameters.forEach((key, value) {
            debugPrint('║   - $key: $value');
          });
        }
        if (uri.fragment.isNotEmpty) {
          debugPrint('║ Fragment: ${uri.fragment}');
        }
        debugPrint('║ Is Main Frame: ${request.isMainFrame}');
      }
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      // Track navigation history
      if (_navigationHistory.length > 20) {
        _navigationHistory.removeAt(0);
      }
      _navigationHistory.add(
        '[${DateTime.now().toString().substring(11, 19)}] ${request.url}',
      );
    } catch (e) {
      debugPrint('[CHECKOUT PAYMENT] Error logging navigation request: $e');
    }
  }

  void _logPageStarted(String url) {
    try {
      final uri = Uri.tryParse(url);
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [CHECKOUT PAYMENT] 🔵 PAGE STARTED');
      debugPrint('║ Time: ${DateTime.now().toIso8601String()}');
      debugPrint('║ URL: $url');
      if (uri != null) {
        debugPrint('║ Host: ${uri.host}');
        debugPrint('║ Path: ${uri.path}');
        // Detect third-party API calls
        if (!uri.host.contains('casheer.com') &&
            !uri.host.contains('consulttechies.com')) {
          debugPrint('║ ⚠️  THIRD-PARTY DOMAIN DETECTED: ${uri.host}');
        }
      }
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
    } catch (e) {
      debugPrint('[CHECKOUT PAYMENT] Error logging page started: $e');
    }
  }

  void _logPageFinished(String url) {
    try {
      final duration =
          _pageStartTime != null
              ? DateTime.now().difference(_pageStartTime!).inMilliseconds
              : null;
      final uri = Uri.tryParse(url);
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [CHECKOUT PAYMENT] ✅ PAGE FINISHED');
      debugPrint('║ Time: ${DateTime.now().toIso8601String()}');
      if (duration != null) {
        debugPrint(
          '║ Load Time: ${duration}ms (${(duration / 1000).toStringAsFixed(2)}s)',
        );
      }
      debugPrint('║ URL: $url');
      if (uri != null) {
        debugPrint('║ Host: ${uri.host}');
        debugPrint('║ Path: ${uri.path}');
        if (uri.queryParameters.isNotEmpty) {
          debugPrint('║ Query Parameters: ${uri.queryParameters}');
        }
      }
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      _pageStartTime = null;
    } catch (e) {
      debugPrint('[CHECKOUT PAYMENT] Error logging page finished: $e');
    }
  }

  void _logLoadingProgress(int progress) {
    debugPrint('[CHECKOUT PAYMENT] 📊 Loading Progress: $progress%');
    if (progress == 100) {
      debugPrint('[CHECKOUT PAYMENT] ✅ Page fully loaded');
    }
  }

  void _logWebResourceError(WebResourceError error) {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [CHECKOUT PAYMENT] ❌ WEB RESOURCE ERROR');
    debugPrint('║ Time: ${DateTime.now().toIso8601String()}');
    debugPrint('║ Error Code: ${error.errorCode}');
    debugPrint('║ Error Type: ${error.errorType}');
    debugPrint('║ Description: ${error.description}');
    debugPrint('║ Failed URL: ${error.url}');

    // Provide more context based on error code
    String? errorContext;
    switch (error.errorCode) {
      case -2:
        errorContext = 'Host lookup failed (DNS/Network issue)';
        break;
      case -6:
        errorContext = 'Connection timed out';
        break;
      case -8:
        errorContext = 'Connection failed (Network unreachable)';
        break;
      case -10:
        errorContext = 'Host not found (DNS resolution failed)';
        break;
      case -14:
        errorContext = 'Timeout (SSL/TLS handshake or connection)';
        break;
    }
    if (errorContext != null) {
      debugPrint('║ Error Context: $errorContext');
    }
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );
  }

  void _handleUrlNavigation(String url) {
    if (_hasCompleted) {
      debugPrint(
        '[CHECKOUT PAYMENT] ⚠️  Ignoring URL navigation - payment already completed',
      );
      return;
    }

    try {
      final uri = Uri.tryParse(url);
      if (uri == null) {
        debugPrint('[CHECKOUT PAYMENT] ⚠️  Invalid URL format: $url');
        return;
      }

      final urlLower = url.toLowerCase();

      // Check for PDTHandlerApp callback (payment completion)
      final isPDTHandlerApp =
          urlLower.contains('pdthandlerapp') || urlLower.contains('pdthandler');

      if (isPDTHandlerApp) {
        debugPrint(
          '╔══════════════════════════════════════════════════════════════',
        );
        debugPrint('║ [CHECKOUT PAYMENT] ✅ PDTHandlerApp CALLBACK DETECTED');
        debugPrint('║ Time: ${DateTime.now().toIso8601String()}');
        debugPrint('║ URL: $url');
        debugPrint('║ Navigation Count: $_navigationCount');
        debugPrint(
          '╚══════════════════════════════════════════════════════════════',
        );

        // Extract order ID from URL
        _extractOrderIdFromUrl(url);

        // Use extracted order ID or fallback to widget.orderId
        final orderIdToUse = _extractedOrderId ?? widget.orderId;

        // Mark as completed to prevent multiple calls
        if (!_hasCompleted && mounted) {
          setState(() {
            _hasCompleted = true;
            _isLoading = true;
          });

          debugPrint(
            '[CHECKOUT PAYMENT] 🎯 Processing payment success for Order ID: $orderIdToUse',
          );

          // Small delay to ensure state updates
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              _handlePaymentSuccess(orderIdToUse);
            }
          });
        }

        // Prevent navigation to the callback URL
        return;
      }

      // Log URL details for debugging (only in debug mode)
      if (kDebugMode && !_hasCompleted) {
        // Only log if it's not the main payment URL to reduce noise
        if (url != widget.paymentUrl) {
          debugPrint('[CHECKOUT PAYMENT] 🔗 URL Navigation: $url');
          if (uri.queryParameters.isNotEmpty) {
            debugPrint('  └─ Query Params: ${uri.queryParameters}');
          }

          // Check for third-party API endpoints
          final isThirdPartyApi =
              uri.path.contains('/api/') ||
              uri.path.contains('/v3/') ||
              uri.path.contains('/v2/') ||
              uri.path.contains('/v1/') ||
              urlLower.contains('/api/');

          if (isThirdPartyApi) {
            debugPrint('  └─ ⚠️  THIRD-PARTY API CALL DETECTED');
          }
        }
      }
    } catch (e, stackTrace) {
      debugPrint('[CHECKOUT PAYMENT] ❌ Error handling URL: $e');
      debugPrint('[CHECKOUT PAYMENT] Stack trace: $stackTrace');
    }
  }

  void _extractOrderIdFromUrl(String url) {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return;

      // Try query parameters first
      final orderIdParam =
          uri.queryParameters['orderId'] ??
          uri.queryParameters['OrderId'] ??
          uri.queryParameters['ORDERID'] ??
          uri.queryParameters['orderid'] ??
          uri.queryParameters['id'] ??
          uri.queryParameters['Id'] ??
          uri.queryParameters['ID'];

      if (orderIdParam != null && orderIdParam.isNotEmpty) {
        final orderId = int.tryParse(orderIdParam);
        if (orderId != null && orderId > 0) {
          debugPrint(
            '[CHECKOUT PAYMENT] Order ID extracted from query: $orderId',
          );
          if (_extractedOrderId != orderId) {
            setState(() {
              _extractedOrderId = orderId;
            });
          }
          return;
        }
      }

      // Try path segments (e.g., /PDTHandlerApp/12345)
      final pathSegments = uri.pathSegments;
      for (var segment in pathSegments) {
        final orderId = int.tryParse(segment);
        if (orderId != null && orderId > 0) {
          debugPrint(
            '[CHECKOUT PAYMENT] Order ID extracted from path: $orderId',
          );
          if (_extractedOrderId != orderId) {
            setState(() {
              _extractedOrderId = orderId;
            });
          }
          return;
        }
      }

      // Try regex pattern in URL
      final orderIdMatch = RegExp(r'[Oo]rder[Ii]d[=:](\d+)').firstMatch(url);
      if (orderIdMatch != null) {
        final orderIdStr = orderIdMatch.group(1);
        if (orderIdStr != null) {
          final orderId = int.tryParse(orderIdStr);
          if (orderId != null && orderId > 0) {
            debugPrint(
              '[CHECKOUT PAYMENT] Order ID extracted from pattern: $orderId',
            );
            if (_extractedOrderId != orderId) {
              setState(() {
                _extractedOrderId = orderId;
              });
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CHECKOUT PAYMENT] Error extracting order ID: $e');
      }
    }
  }

  Future<void> _handlePaymentSuccess(int orderId) async {
    if (!mounted) return;

    try {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [CHECKOUT PAYMENT] 🎉 HANDLING PAYMENT SUCCESS');
      debugPrint('║ Time: ${DateTime.now().toIso8601String()}');
      debugPrint('║ Order ID: $orderId');
      debugPrint('║ Total Navigations: $_navigationCount');
      debugPrint('║ Navigation History (last 5):');
      final recentHistory =
          _navigationHistory.length > 5
              ? _navigationHistory.sublist(_navigationHistory.length - 5)
              : _navigationHistory;
      for (var entry in recentHistory) {
        debugPrint('║   - $entry');
      }
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      debugPrint(
        '[CHECKOUT PAYMENT] 📥 Fetching order details for Order ID: $orderId',
      );
      final fetchStartTime = DateTime.now();

      // Fetch order details
      final orderRepo = ref.read(orderRepositoryProvider);
      final orderDetails = await orderRepo.getOrderDetails(orderId);

      final fetchDuration =
          DateTime.now().difference(fetchStartTime).inMilliseconds;

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [CHECKOUT PAYMENT] ✅ ORDER DETAILS RETRIEVED');
      debugPrint(
        '║ Fetch Duration: ${fetchDuration}ms (${(fetchDuration / 1000).toStringAsFixed(2)}s)',
      );
      debugPrint('║ Order ID: $orderId');
      debugPrint('║ Order Number: ${orderDetails.orderNumber}');
      debugPrint('║ Order Status: ${orderDetails.orderStatus}');
      debugPrint('║ Payment Status: ${orderDetails.paymentStatus ?? 'N/A'}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      if (!mounted) return;

      // Close WebView first
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Small delay to ensure WebView is closed
      await Future.delayed(const Duration(milliseconds: 300));

      // Refresh cart in background to ensure cart icon shows latest values (after clearCart)
      ref.read(cartControllerProvider.notifier).loadCart();

      // Call the callback with success - parent will handle navigation and cart clearing
      if (mounted) {
        widget.onPaymentComplete(
          true,
          null,
          'Payment completed successfully',
          orderId,
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;

      debugPrint(
        '[CHECKOUT PAYMENT] Error fetching order details: ${e.message}',
      );

      // Still show success but with a warning
      widget.onPaymentComplete(
        true,
        null,
        'Payment completed, but unable to load order details',
        orderId,
      );

      // Refresh cart in background to ensure cart icon shows latest values
      ref.read(cartControllerProvider.notifier).loadCart();

      if (mounted) {
        Navigator.of(context).pop(); // Close WebView
        await showApiErrorDialog(
          context,
          message:
              'Payment was successful, but we could not load order details. Please check your order history.',
        );
      }
    } catch (e, stackTrace) {
      if (!mounted) return;

      debugPrint('[CHECKOUT PAYMENT] Unexpected error: $e');
      debugPrint('[CHECKOUT PAYMENT] Stack trace: $stackTrace');

      // Still show success but with a warning
      widget.onPaymentComplete(
        true,
        null,
        'Payment completed, but unable to load order details',
        orderId,
      );

      // Refresh cart in background to ensure cart icon shows latest values
      ref.read(cartControllerProvider.notifier).loadCart();

      if (mounted) {
        Navigator.of(context).pop(); // Close WebView
        await showApiErrorDialog(
          context,
          message:
              'Payment was successful, but we encountered an error. Please check your order history.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleBack() async {
    if (_hasCompleted) {
      // If payment is completed, just close
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    // Show confirmation dialog before closing
    final shouldClose = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Cancel Payment?',
              style: AyarTheme.title.copyWith(fontSize: 28),
            ),
            content: Text(
              'Are you sure you want to cancel the payment?',
              style: AyarTheme.body.copyWith(fontSize: 21),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No', style: AyarTheme.body.copyWith(fontSize: 21)),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  'Yes',
                  style: AyarTheme.body.copyWith(fontSize: 21),
                ),
              ),
            ],
          ),
    );

    if (shouldClose == true && mounted) {
      debugPrint(
        '[CHECKOUT PAYMENT] ⚠️  User cancelled payment - sending user back to home',
      );
      debugPrint(
        '[CHECKOUT PAYMENT] ⚠️  Cart will NOT be cleared (payment cancelled)',
      );
      // Refresh cart in background to ensure cart icon shows latest values
      ref.read(cartControllerProvider.notifier).loadCart();
      // Pass success = false; callback will navigate to home (popUntil first route)
      widget.onPaymentComplete(false, null, 'Payment cancelled by user', null);
      // Do not pop here - onPaymentComplete in checkout_screen will popUntil(home)
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: Column(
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
              onBack: _handleBack,
              showFilter: false,
              showCart: false,
              centerContent: SubAppBarCenter(title: 'Complete Payment'),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                WebViewWidget(controller: _controller),
                if (_isLoading)
                  Container(
                    color: AyarTheme.charcoal,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            color: AyarTheme.gold,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            _hasCompleted
                                ? 'Processing payment...'
                                : 'Loading payment page...',
                            style: AyarTheme.body.copyWith(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Clean up resources if needed
    super.dispose();
  }
}
