import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebViewScreen extends ConsumerStatefulWidget {
  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.trackId,
    required this.onPaymentComplete,
  });

  final String paymentUrl;
  final String? trackId;
  final Function(bool success, String? message) onPaymentComplete;

  @override
  ConsumerState<PaymentWebViewScreen> createState() =>
      _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends ConsumerState<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _isCheckingStatus = false;
  bool _hasCheckedStatus = false;
  bool _webviewVisible = true;
  String? _currentTrackId;

  @override
  void initState() {
    super.initState();
    debugPrint('╔══════════════════════════════════════════════════════════════');
    debugPrint('║ [PAYMENT WEBVIEW] Step 1: Initializing PaymentWebViewScreen');
    debugPrint('║ Payment URL: ${widget.paymentUrl}');
    debugPrint('║ Initial TrackId: ${widget.trackId}');
    debugPrint('╚══════════════════════════════════════════════════════════════');
    
    _currentTrackId = widget.trackId;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            debugPrint('╔══════════════════════════════════════════════════════════════');
            debugPrint('║ [PAYMENT WEBVIEW] Step: onNavigationRequest triggered');
            debugPrint('║ URL: ${request.url}');
            debugPrint('╚══════════════════════════════════════════════════════════════');
            
            // Extract trackId from URL if present
            _extractTrackIdFromUrl(request.url);
            
            // Check if this is the final payment callback URL (PDTHandlerWalletApp)
            final url = request.url;
            final urlLower = url.toLowerCase();
            final uri = Uri.tryParse(url);
            final resultParam = uri?.queryParameters['result']?.toUpperCase();
            
            debugPrint('[PAYMENT WEBVIEW] Checking URL for payment completion...');
            debugPrint('[PAYMENT WEBVIEW] URL: $url');
            debugPrint('[PAYMENT WEBVIEW] Contains PDTHandlerWalletApp: ${urlLower.contains('pdthandlerwalletapp')}');
            debugPrint('[PAYMENT WEBVIEW] Result parameter: $resultParam');
            debugPrint('[PAYMENT WEBVIEW] Current TrackId: $_currentTrackId');
            
            // Check if this is the final payment callback URL (PDTHandlerWalletApp)
            // This is the final callback URL regardless of result (CAPTURED, FAILED, etc.)
            if (urlLower.contains('pdthandlerwalletapp') && 
                _currentTrackId != null) {
              debugPrint('╔══════════════════════════════════════════════════════════════');
              debugPrint('║ [PAYMENT WEBVIEW] ✅ FINAL PAYMENT CALLBACK DETECTED!');
              debugPrint('║ URL: $url');
              debugPrint('║ TrackId: $_currentTrackId');
              debugPrint('║ Result: $resultParam');
              debugPrint('╚══════════════════════════════════════════════════════════════');
              
              // Close webview and check payment status
              if (mounted && !_hasCheckedStatus && !_isCheckingStatus) {
                debugPrint('[PAYMENT WEBVIEW] Closing webview and checking payment status...');
                setState(() {
                  _webviewVisible = false;
                  _isCheckingStatus = true;
                });
                
                // Small delay to ensure state updates, then check status
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    _checkPaymentStatus();
                  }
                });
              }
              
              // Prevent navigation to the callback URL (we'll handle it ourselves)
              return NavigationDecision.prevent;
            }
            
            // Legacy check for other completion indicators (keep for backward compatibility)
            if (urlLower.contains('success') ||
                urlLower.contains('completed') ||
                urlLower.contains('payment-success') ||
                urlLower.contains('callback') ||
                urlLower.contains('return') ||
                urlLower.contains('redirect')) {
              debugPrint('[PAYMENT WEBVIEW] Payment completion indicator detected in URL!');
              if (!_hasCheckedStatus && !_isCheckingStatus) {
                debugPrint('[PAYMENT WEBVIEW] Scheduling payment status check in 2 seconds...');
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted && !_hasCheckedStatus) {
                    debugPrint('[PAYMENT WEBVIEW] Executing scheduled payment status check...');
                    _checkPaymentStatus();
                  }
                });
              }
            }
            return NavigationDecision.navigate;
          },
          onPageFinished: (url) {
            debugPrint('╔══════════════════════════════════════════════════════════════');
            debugPrint('║ [PAYMENT WEBVIEW] Step: onPageFinished triggered');
            debugPrint('║ Complete Return URL: $url');
            debugPrint('║ Current TrackId: $_currentTrackId');
            debugPrint('║ Widget TrackId: ${widget.trackId}');
            debugPrint('╚══════════════════════════════════════════════════════════════');
            
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            
            // Extract trackId from URL if present
            _extractTrackIdFromUrl(url);
            
            // Check if this is the final payment callback URL (PDTHandlerWalletApp)
            final urlLower = url.toLowerCase();
            final uri = Uri.tryParse(url);
            final resultParam = uri?.queryParameters['result']?.toUpperCase();
            
            debugPrint('[PAYMENT WEBVIEW] Checking finished URL for payment completion...');
            debugPrint('[PAYMENT WEBVIEW] Contains PDTHandlerWalletApp: ${urlLower.contains('pdthandlerwalletapp')}');
            debugPrint('[PAYMENT WEBVIEW] Result parameter: $resultParam');
            
            // Check if this is the final payment callback URL (PDTHandlerWalletApp)
            // This is the final callback URL regardless of result (CAPTURED, FAILED, etc.)
            if (urlLower.contains('pdthandlerwalletapp') && 
                _currentTrackId != null &&
                !_hasCheckedStatus &&
                !_isCheckingStatus) {
              debugPrint('╔══════════════════════════════════════════════════════════════');
              debugPrint('║ [PAYMENT WEBVIEW] ✅ FINAL PAYMENT CALLBACK DETECTED (onPageFinished)!');
              debugPrint('║ URL: $url');
              debugPrint('║ TrackId: $_currentTrackId');
              debugPrint('║ Result: $resultParam');
              debugPrint('╚══════════════════════════════════════════════════════════════');
              
              // Close webview and check payment status
              if (mounted) {
                debugPrint('[PAYMENT WEBVIEW] Closing webview and checking payment status...');
                setState(() {
                  _webviewVisible = false;
                  _isCheckingStatus = true;
                });
                
                // Small delay to ensure state updates, then check status
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    _checkPaymentStatus();
                  }
                });
              }
              return;
            }
            
            // Legacy check for other completion indicators (keep for backward compatibility)
            if (urlLower.contains('success') ||
                urlLower.contains('completed') ||
                urlLower.contains('callback') ||
                urlLower.contains('return') ||
                urlLower.contains('redirect')) {
              debugPrint('[PAYMENT WEBVIEW] Payment completion indicator detected in finished URL!');
              if (!_hasCheckedStatus && !_isCheckingStatus) {
                debugPrint('[PAYMENT WEBVIEW] Scheduling payment status check in 2 seconds...');
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted && !_hasCheckedStatus) {
                    debugPrint('[PAYMENT WEBVIEW] Executing scheduled payment status check from onPageFinished...');
                    _checkPaymentStatus();
                  }
                });
              }
            }
          },
          onPageStarted: (url) {
            debugPrint('╔══════════════════════════════════════════════════════════════');
            debugPrint('║ [PAYMENT WEBVIEW] Step: onPageStarted triggered');
            debugPrint('║ URL: $url');
            debugPrint('╚══════════════════════════════════════════════════════════════');
            
            if (mounted) {
              setState(() {
                _isLoading = true;
              });
            }
            
            // Extract trackId from URL if present
            _extractTrackIdFromUrl(url);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
    
    debugPrint('[PAYMENT WEBVIEW] WebView controller configured and loading payment URL...');
  }

  void _extractTrackIdFromUrl(String url) {
    try {
      debugPrint('[PAYMENT WEBVIEW] Extracting TrackId from URL: $url');
      final uri = Uri.parse(url);
      debugPrint('[PAYMENT WEBVIEW] Parsed URI - Path: ${uri.path}, Query: ${uri.query}');
      debugPrint('[PAYMENT WEBVIEW] All query parameters: ${uri.queryParameters}');
      
      // Check for trackId in query parameters (case-insensitive)
      final trackIdParam = uri.queryParameters['trackId'] ??
          uri.queryParameters['trackid'] ??
          uri.queryParameters['TrackId'] ??
          uri.queryParameters['TRACKID'] ??
          uri.queryParameters['track_id'] ??
          uri.queryParameters['trackingId'] ??
          uri.queryParameters['TrackingId'];
      
      if (trackIdParam != null && trackIdParam.isNotEmpty) {
        debugPrint('[PAYMENT WEBVIEW] TrackId extracted from URL: $trackIdParam');
        debugPrint('[PAYMENT WEBVIEW] Previous TrackId: $_currentTrackId');
        _currentTrackId = trackIdParam;
        debugPrint('[PAYMENT WEBVIEW] Updated current TrackId to: $_currentTrackId');
      } else {
        debugPrint('[PAYMENT WEBVIEW] No TrackId found in URL query parameters');
      }
    } catch (e, stackTrace) {
      debugPrint('[PAYMENT WEBVIEW] Error extracting TrackId from URL: $e');
      debugPrint('[PAYMENT WEBVIEW] Stack trace: $stackTrace');
    }
  }


  Future<void> _checkPaymentStatus() async {
    debugPrint('╔══════════════════════════════════════════════════════════════');
    debugPrint('║ [PAYMENT WEBVIEW] Step: _checkPaymentStatus called');
    debugPrint('║ Current TrackId: $_currentTrackId');
    debugPrint('║ Widget TrackId: ${widget.trackId}');
    debugPrint('║ Is Checking Status: $_isCheckingStatus');
    debugPrint('║ Has Checked Status: $_hasCheckedStatus');
    debugPrint('╚══════════════════════════════════════════════════════════════');
    
    // Use trackId from URL if available, otherwise use the one from AddFund response
    final trackIdToUse = _currentTrackId ?? widget.trackId;
    debugPrint('[PAYMENT WEBVIEW] TrackId to use: $trackIdToUse');
    
    if (_isCheckingStatus && _hasCheckedStatus) {
      debugPrint('[PAYMENT WEBVIEW] Payment status check already completed, skipping...');
      return;
    }
    
    if (trackIdToUse == null) {
      debugPrint('[PAYMENT WEBVIEW] ERROR: No TrackId available for payment status check!');
      if (mounted) {
        widget.onPaymentComplete(false, 'No payment tracking ID available');
        Navigator.of(context).pop();
      }
      return;
    }
    
    if (!mounted) return;
    
    setState(() {
      _isCheckingStatus = true;
      _webviewVisible = false; // Hide webview while checking status
    });
    
    debugPrint('[PAYMENT WEBVIEW] Starting payment status check with TrackId: $trackIdToUse');

    try {
      debugPrint('[PAYMENT WEBVIEW] Calling vaultController.checkPaymentStatus...');
      final controller = ref.read(vaultControllerProvider.notifier);
      final response = await controller.checkPaymentStatus(
        trackId: trackIdToUse,
      );

      debugPrint('╔══════════════════════════════════════════════════════════════');
      debugPrint('║ [PAYMENT WEBVIEW] Payment status check response received');
      debugPrint('║ Response: $response');
      debugPrint('║ Success: ${response?.success}');
      debugPrint('║ Payment Status: ${response?.paymentStatus}');
      debugPrint('║ Message: ${response?.message}');
      debugPrint('║ Transaction ID: ${response?.transactionId}');
      debugPrint('║ Updated Balance: ${response?.updatedBalance}');
      debugPrint('║ TrackId: ${response?.trackId}');
      debugPrint('║ Widget mounted: $mounted');
      debugPrint('╚══════════════════════════════════════════════════════════════');

      if (mounted) {
        _hasCheckedStatus = true;
        setState(() {
          _isCheckingStatus = false;
        });
        
        if (response?.success == true && response?.paymentStatus == true) {
          // Payment successful
          debugPrint('╔══════════════════════════════════════════════════════════════');
          debugPrint('║ [PAYMENT WEBVIEW] ✅ PAYMENT SUCCESSFUL!');
          debugPrint('║ Message: ${response?.message ?? 'Payment successful'}');
          debugPrint('║ Transaction ID: ${response?.transactionId}');
          debugPrint('║ Updated Balance: ${response?.updatedBalance}');
          debugPrint('║ Calling onPaymentComplete callback with success=true...');
          debugPrint('╚══════════════════════════════════════════════════════════════');
          
          // Call callback first, then close
          widget.onPaymentComplete(true, response?.message ?? 'Payment successful');
          
          debugPrint('[PAYMENT WEBVIEW] Popping navigation context...');
          if (mounted) {
            Navigator.of(context).pop();
            debugPrint('[PAYMENT WEBVIEW] Navigation context popped successfully');
          }
        } else {
          // Payment failed or pending
          debugPrint('╔══════════════════════════════════════════════════════════════');
          debugPrint('║ [PAYMENT WEBVIEW] ❌ PAYMENT FAILED OR PENDING');
          debugPrint('║ Success: ${response?.success}');
          debugPrint('║ Payment Status: ${response?.paymentStatus}');
          debugPrint('║ Message: ${response?.message ?? 'Payment verification failed'}');
          debugPrint('║ Calling onPaymentComplete callback with success=false...');
          debugPrint('╚══════════════════════════════════════════════════════════════');
          
          // Call callback first, then close
          widget.onPaymentComplete(
            false,
            response?.message ?? 'Payment verification failed',
          );
          
          debugPrint('[PAYMENT WEBVIEW] Popping navigation context after failure...');
          if (mounted) {
            Navigator.of(context).pop();
            debugPrint('[PAYMENT WEBVIEW] Navigation context popped after failure');
          }
        }
      } else {
        debugPrint('[PAYMENT WEBVIEW] Widget not mounted, cannot process payment status');
      }
    } catch (e, stackTrace) {
      debugPrint('╔══════════════════════════════════════════════════════════════');
      debugPrint('║ [PAYMENT WEBVIEW] ❌ EXCEPTION during payment status check!');
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint('║ Widget mounted: $mounted');
      debugPrint('╚══════════════════════════════════════════════════════════════');
      
      if (mounted) {
        _hasCheckedStatus = true;
        setState(() {
          _isCheckingStatus = false;
        });
        debugPrint('[PAYMENT WEBVIEW] Calling onPaymentComplete callback with error...');
        widget.onPaymentComplete(false, 'Error checking payment status: $e');
        
        debugPrint('[PAYMENT WEBVIEW] Popping navigation context after error...');
        Navigator.of(context).pop();
        debugPrint('[PAYMENT WEBVIEW] Navigation context popped after error');
      }
    }
  }

  Future<void> _handleRefresh() async {
    debugPrint('[PAYMENT WEBVIEW] Refresh button tapped');
    final trackIdToUse = _currentTrackId ?? widget.trackId;
    debugPrint('[PAYMENT WEBVIEW] TrackId to use for refresh: $trackIdToUse');
    debugPrint('[PAYMENT WEBVIEW] Is checking status: $_isCheckingStatus');
    
    if (trackIdToUse != null && !_isCheckingStatus) {
      debugPrint('[PAYMENT WEBVIEW] Triggering payment status check from refresh...');
      await _checkPaymentStatus();
    } else {
      debugPrint('[PAYMENT WEBVIEW] Cannot refresh: TrackId=${trackIdToUse != null}, IsChecking=${_isCheckingStatus}');
    }
  }

  Future<void> _handleBack() async {
    debugPrint('╔══════════════════════════════════════════════════════════════');
    debugPrint('║ [PAYMENT WEBVIEW] Back button tapped');
    debugPrint('║ Has checked status: $_hasCheckedStatus');
    debugPrint('║ Is checking status: $_isCheckingStatus');
    debugPrint('╚══════════════════════════════════════════════════════════════');
    
    // Check payment status before closing if not already checked
    final trackIdToUse = _currentTrackId ?? widget.trackId;
    debugPrint('[PAYMENT WEBVIEW] TrackId to use: $trackIdToUse');
    
    if (trackIdToUse != null && !_hasCheckedStatus && !_isCheckingStatus) {
      debugPrint('[PAYMENT WEBVIEW] Payment status not checked yet, checking before closing...');
      await _checkPaymentStatus();
      // Wait a bit for the check to complete
      debugPrint('[PAYMENT WEBVIEW] Waiting 500ms for payment status check to complete...');
      await Future.delayed(const Duration(milliseconds: 500));
      debugPrint('[PAYMENT WEBVIEW] Wait completed, proceeding to close...');
    } else {
      debugPrint('[PAYMENT WEBVIEW] Skipping payment status check (TrackId=${trackIdToUse != null}, HasChecked=$_hasCheckedStatus, IsChecking=$_isCheckingStatus)');
    }
    
    if (mounted) {
      debugPrint('[PAYMENT WEBVIEW] Popping navigation context from back button...');
      Navigator.of(context).pop();
      debugPrint('[PAYMENT WEBVIEW] Navigation context popped from back button');
    } else {
      debugPrint('[PAYMENT WEBVIEW] Widget not mounted, cannot pop');
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackIdToUse = _currentTrackId ?? widget.trackId;
    
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: AyarAppBar(
                onRefresh: _handleRefresh,
                refreshLabel: 'Check Payment Status',
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SubAppBar(
                onBack: _handleBack,
                showFilter: false,
                showCart: false,
                centerContent: SubAppBarCenter(
                  title: 'Complete Payment',
                  trailingWidget: trackIdToUse != null
                      ? (_isCheckingStatus
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AyarTheme.gold,
                              ),
                            )
                          : GestureDetector(
                              onTap: _isCheckingStatus ? null : _checkPaymentStatus,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AyarTheme.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: const Icon(Icons.refresh, color: AyarTheme.gold, size: 20),
                              ),
                            ))
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Stack(
                children: [
                  // WebView - hidden when checking payment status
                  if (_webviewVisible)
                    WebViewWidget(controller: _controller),
                  
                  // Loading indicator - shown when webview is loading or checking payment status
                  if (_isLoading || _isCheckingStatus)
                    Container(
                      color: AyarTheme.charcoal,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(color: AyarTheme.gold),
                            if (_isCheckingStatus) ...[
                              const SizedBox(height: 24),
                              Text(
                                'Verifying payment...',
                                style: AyarTheme.body.copyWith(
                                  color: AyarTheme.textPrimary,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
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

