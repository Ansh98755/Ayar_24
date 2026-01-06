import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/features/vault/model/vault_models.dart';
import 'package:ayar_app/features/vault/repository/vault_repository.dart';
import 'package:ayar_app/features/vault/view/screens/payment_webview_screen.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/otp_input_dialog.dart';
import 'package:ayar_app/widgets/payment_success_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BuyMetalDialog extends ConsumerStatefulWidget {
  const BuyMetalDialog({
    super.key,
    required this.metalType,
    required this.buyPricePerGram,
    required this.buyPriceFormatted,
    required this.weight,
    required this.totalAmount,
    this.onPaymentSuccess,
  });

  final String metalType; // 'Gold' or 'Silver'
  final double buyPricePerGram;
  final String buyPriceFormatted;
  final double weight;
  final double totalAmount;
  final VoidCallback? onPaymentSuccess;

  static Future<void> show(
    BuildContext context, {
    required String metalType,
    required double buyPricePerGram,
    required String buyPriceFormatted,
    required double weight,
    required double totalAmount,
    VoidCallback? onPaymentSuccess,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => BuyMetalDialog(
            metalType: metalType,
            buyPricePerGram: buyPricePerGram,
            buyPriceFormatted: buyPriceFormatted,
            weight: weight,
            totalAmount: totalAmount,
            onPaymentSuccess: onPaymentSuccess,
          ),
    );
  }

  @override
  ConsumerState<BuyMetalDialog> createState() => _BuyMetalDialogState();
}

class _BuyMetalDialogState extends ConsumerState<BuyMetalDialog> {
  PaymentOptionDto? _selectedPaymentMethod;
  List<PaymentOptionDto> _paymentOptions = [];
  bool _loading = false;
  bool _loadingPaymentOptions = false;

  @override
  void initState() {
    super.initState();
    _loadPaymentOptions();
  }

  Future<void> _loadPaymentOptions() async {
    setState(() => _loadingPaymentOptions = true);
    try {
      final controller = ref.read(vaultControllerProvider.notifier);
      final response = await controller.getPaymentOptions();
      if (mounted) {
        setState(() {
          _loadingPaymentOptions = false;
          _paymentOptions = response?.paymentOptions ?? [];
          if (_paymentOptions.isNotEmpty) {
            _selectedPaymentMethod = _paymentOptions.firstWhere(
              (p) => p.isAvailable,
              orElse: () => _paymentOptions.first,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingPaymentOptions = false;
          _paymentOptions = [];
        });
        showApiErrorDialog(
          context,
          message: 'Failed to load payment options: $e',
        );
      }
    }
  }

  Future<String?> _requestOtp() async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(vaultRepositoryProvider);
      final response = await repo.sendVaultOtp();
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'OTP sent successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showApiErrorDialog(context, message: 'Failed to send OTP: $e');
      }
      return null;
    }
    if (!mounted) return null;
    return OtpInputDialog.show(context);
  }

  IconData _getPaymentIcon(String? paymentMethod) {
    if (paymentMethod == null) return Icons.payment;
    final method = paymentMethod.toLowerCase();
    if (method.contains('card') ||
        method.contains('credit') ||
        method.contains('debit')) {
      return Icons.credit_card;
    } else if (method.contains('wallet')) {
      return Icons.account_balance_wallet;
    } else if (method.contains('bank') || method.contains('transfer')) {
      return Icons.account_balance;
    } else if (method.contains('cash')) {
      return Icons.money;
    } else if (method.contains('knet') || method.contains('k-net')) {
      return Icons.payment;
    }
    return Icons.payment;
  }

  Future<void> _submit() async {
    if (_loading) return;

    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    if (widget.weight <= 0) {
      showApiErrorDialog(context, message: 'Invalid weight');
      return;
    }

    try {
      // Step 1: Request OTP
      final otp = await _requestOtp();
      if (!mounted || otp == null || otp.isEmpty) return;

      // Step 2: Call Buy API with weight and OTP
      setState(() => _loading = true);
      final controller = ref.read(vaultControllerProvider.notifier);
      VaultApiResponse? response;

      if (widget.metalType.toLowerCase() == 'gold') {
        response = await controller.buyGold(
          weight: widget.weight,
          paymentMethod: _selectedPaymentMethod?.paymentMethod,
          otp: otp,
        );
      } else {
        response = await controller.buySilver(
          weight: widget.weight,
          paymentMethod: _selectedPaymentMethod?.paymentMethod,
          otp: otp,
        );
      }

      if (mounted) {
        setState(() => _loading = false);

        if (response?.success == true && response?.paymentUrl != null) {
          // Close the dialog first
          Navigator.of(context).pop();

          // Step 3: Open payment webview
          if (!mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => PaymentWebViewScreen(
                    paymentUrl: response!.paymentUrl!,
                    trackId: response.trackId,
                    onPaymentComplete: (success, message) async {
                      if (success) {
                        // Step 4: Refresh vault data after successful payment
                        // Check if widget is still mounted before using ref
                        if (mounted) {
                          try {
                            await ref
                                .read(vaultControllerProvider.notifier)
                                .load(force: true);
                          } catch (e) {
                            debugPrint('[BUY METAL DIALOG] Error refreshing vault data: $e');
                          }
                        }
                        
                        if (context.mounted) {
                          // Show success dialog with animation
                          await PaymentSuccessDialog.show(
                            context,
                            message: message ??
                                '${widget.metalType} purchased successfully',
                          );
                          
                          // Clear input fields if callback provided
                          if (widget.onPaymentSuccess != null) {
                            widget.onPaymentSuccess!();
                          }
                        }
                      } else {
                        if (context.mounted) {
                          showApiErrorDialog(
                            context,
                            message: message ?? 'Payment verification failed',
                          );
                        }
                      }
                    },
                  ),
            ),
          );
        } else if (response?.success == true) {
          // No payment URL needed (e.g., paid from wallet balance)
          Navigator.of(context).pop();
          
          // Show success dialog
          if (context.mounted) {
            await PaymentSuccessDialog.show(
              context,
              message: response?.message ??
                  '${widget.metalType} purchased successfully',
            );
            
            // Clear input fields if callback provided
            if (widget.onPaymentSuccess != null) {
              widget.onPaymentSuccess!();
            }
          }
          
          // Refresh vault data
          if (mounted) {
            try {
              ref.read(vaultControllerProvider.notifier).load(force: true);
            } catch (e) {
              debugPrint('[BUY METAL DIALOG] Error refreshing vault data: $e');
            }
          }
        } else {
          showApiErrorDialog(
            context,
            message: response?.message ?? 'Failed to buy ${widget.metalType}',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showApiErrorDialog(context, message: 'Error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'Buy ${widget.metalType}',
                    style: AyarTheme.title.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white70, width: 1.2),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white70,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F2C31),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Weight:',
                          style: AyarTheme.body.copyWith(color: Colors.white70),
                        ),
                        Text(
                          '${widget.weight.toStringAsFixed(3)} gm',
                          style: AyarTheme.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price per gram:',
                          style: AyarTheme.body.copyWith(color: Colors.white70),
                        ),
                        Text(
                          widget.buyPriceFormatted,
                          style: AyarTheme.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Amount:',
                          style: AyarTheme.body.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${widget.totalAmount.toStringAsFixed(3)} KD',
                          style: AyarTheme.title.copyWith(
                            fontSize: 18,
                            color: AyarTheme.gold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Payment Method',
                style: AyarTheme.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              if (_loadingPaymentOptions)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: const Center(
                    child: CircularProgressIndicator(color: AyarTheme.gold),
                  ),
                )
              else if (_paymentOptions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F2C31),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.payment_outlined,
                        color: Colors.orange.shade300,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Payment Methods Available',
                        style: AyarTheme.body.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please try again later or contact support.',
                        textAlign: TextAlign.center,
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Payment Options List
                ...List.generate(_paymentOptions.length, (index) {
                  final option = _paymentOptions[index];
                  final isSelected = _selectedPaymentMethod == option;
                  final isAvailable = option.isAvailable;

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < _paymentOptions.length - 1 ? 10 : 0,
                    ),
                    child: InkWell(
                      onTap:
                          isAvailable
                              ? () => setState(
                                () => _selectedPaymentMethod = option,
                              )
                              : null,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AyarTheme.gold.withOpacity(0.1)
                                  : const Color(0xFF2F2C31),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                isSelected
                                    ? AyarTheme.gold
                                    : (isAvailable
                                        ? Colors.white.withOpacity(0.1)
                                        : Colors.white.withOpacity(0.05)),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Payment Icon
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _getPaymentIcon(option.paymentMethod),
                                color:
                                    isSelected
                                        ? AyarTheme.gold
                                        : (isAvailable
                                            ? Colors.white70
                                            : Colors.white38),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Payment Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          option.name ??
                                              option.paymentMethod ??
                                              'Unknown Payment',
                                          style: AyarTheme.body.copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                            color:
                                                isAvailable
                                                    ? Colors.white
                                                    : Colors.white54,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (!isAvailable) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            'Unavailable',
                                            style: AyarTheme.body.copyWith(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red.shade300,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (option.description != null &&
                                      option.description!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      option.description!,
                                      style: AyarTheme.body.copyWith(
                                        color: Colors.white54,
                                        fontSize: 13,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                  if (option.walletBalanceFormatted !=
                                      null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Balance: ${option.walletBalanceFormatted}',
                                      style: AyarTheme.body.copyWith(
                                        color: AyarTheme.gold.withOpacity(0.8),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            // Selection Indicator
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    isSelected
                                        ? AyarTheme.gold
                                        : Colors.transparent,
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? AyarTheme.gold
                                          : Colors.white38,
                                  width: 2,
                                ),
                              ),
                              child:
                                  isSelected
                                      ? const Icon(
                                        Icons.check,
                                        color: AyarTheme.charcoal,
                                        size: 16,
                                      )
                                      : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AyarTheme.gold,
                    foregroundColor: AyarTheme.charcoal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child:
                      _loading
                          ? const CircularProgressIndicator(
                            color: AyarTheme.charcoal,
                          )
                          : Text(
                            'Buy ${widget.metalType}',
                            style: AyarTheme.body.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AyarTheme.charcoal,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
