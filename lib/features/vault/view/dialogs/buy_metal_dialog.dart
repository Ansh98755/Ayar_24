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
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

  Widget _buildPaymentOptionCard({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    required bool showLogo,
    String? balance,
    bool isInsufficient = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: 70.h),
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: const Color(0xFF312F30),
          borderRadius: BorderRadius.circular(8),
          // border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Radio Button
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFFFBE896), width: 1),
              ),
              child:
                  isSelected
                      ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AyarTheme.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                      : null,
            ),
            const SizedBox(width: 12),
            // Logo placeholder (for K-NET)
            if (showLogo) ...[
              Container(
                width: 60,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    'K-NET',
                    style: AyarTheme.body.copyWith(
                      fontSize:
                          16.sp, // Increased from 10 to 16.sp for better visibility
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            // Title and Balance
            Expanded(
              child:
                  title.toLowerCase().contains('wallet') || balance != null
                      ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AyarTheme.body.copyWith(
                                fontSize: 20.h,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (balance != null) ...[
                            const SizedBox(width: 12),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  balance!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AyarTheme.body.copyWith(
                                    fontSize: 20.h,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                // const SizedBox(height: 2),
                                Text(
                                  isInsufficient
                                      ? 'Insufficient Funds'
                                      : 'Available Funds',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AyarTheme.body.copyWith(
                                    fontSize: 16.h,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFFFFFFFF),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      )
                      : Text(
                        title,
                        style: AyarTheme.body.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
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
      // Step 1: Check if OTP is required and request if needed
      String? otp;
      final vaultState = ref.read(vaultControllerProvider);
      final enableOtp =
          widget.metalType.toLowerCase() == 'gold'
              ? (vaultState.vault?.enableBuyGoldOtp ?? true)
              : (vaultState.vault?.enableBuySilverOtp ?? true);

      if (enableOtp) {
        otp = await _requestOtp();
        if (!mounted || otp == null || otp.isEmpty) return;
      } else {
        debugPrint(
          '[BUY METAL DIALOG] OTP verification disabled for ${widget.metalType}, proceeding without OTP',
        );
      }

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
                            debugPrint(
                              '[BUY METAL DIALOG] Error refreshing vault data: $e',
                            );
                          }
                        }

                        if (context.mounted) {
                          // Show success dialog with animation
                          await PaymentSuccessDialog.show(
                            context,
                            message:
                                message ??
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
              message:
                  response?.message ??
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
        color: Color(0xFF404040),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        bottom: 96.h,
        left: 16.w,
        top: 10.h,
        right: 16.w,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.end,
              //   children: [
              //     IconButton(
              //       onPressed: () => Navigator.of(context).maybePop(),
              //       icon: Container(
              //         decoration: BoxDecoration(
              //           shape: BoxShape.circle,
              //           border: Border.all(color: Colors.white70, width: 1.2),
              //         ),
              //         padding: const EdgeInsets.all(6),
              //         child: const Icon(
              //           Icons.close,
              //           color: Colors.white70,
              //           size: 16,
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              Center(
                child: SvgPicture.asset(
                  'assets/icons/model_bar.svg',
                  width: 160.w,
                ),
              ),
              SizedBox(height: 14.h),
              Text('Payment Options', style: AyarTheme.title),
              SizedBox(height: 16.h),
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
                          fontSize:
                              18.sp, // Increased from 14 to 18.sp for better visibility
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Payment Options Cards - Dynamic from API
                Column(
                  children:
                      _paymentOptions.where((option) => option.isAvailable).map(
                        (option) {
                          final isSelected = _selectedPaymentMethod == option;
                          final isKnet =
                              option.paymentMethod?.toLowerCase().contains(
                                    'knet',
                                  ) ==
                                  true ||
                              option.paymentMethod?.toLowerCase().contains(
                                    'k-net',
                                  ) ==
                                  true ||
                              option.name?.toLowerCase().contains('knet') ==
                                  true ||
                              option.name?.toLowerCase().contains('k-net') ==
                                  true;
                          final isWallet =
                              option.paymentMethod?.toLowerCase().contains(
                                    'wallet',
                                  ) ==
                                  true ||
                              option.name?.toLowerCase().contains('wallet') ==
                                  true ||
                              option.walletBalanceFormatted != null;

                          final title =
                              option.name ??
                              option.paymentMethod ??
                              'Payment Method';
                          final walletBalance =
                              isWallet ? option.walletBalanceFormatted : null;
                          final isInsufficient =
                              isWallet &&
                              option.walletBalance != null &&
                              option.walletBalance! < widget.totalAmount;

                          return Padding(
                            padding: EdgeInsets.only(
                              bottom:
                                  _paymentOptions.indexOf(option) <
                                          _paymentOptions.length - 1
                                      ? 12
                                      : 0,
                            ),
                            child: _buildPaymentOptionCard(
                              title: title,
                              isSelected: isSelected,
                              onTap: () {
                                setState(() => _selectedPaymentMethod = option);
                              },
                              showLogo: isKnet,
                              balance: walletBalance,
                              isInsufficient: isInsufficient,
                            ),
                          );
                        },
                      ).toList(),
                ),
              const SizedBox(height: 24),
              Center(
                child: SizedBox(
                  width: 160.w,
                  height: 40.h,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AyarTheme.gold,
                      foregroundColor: AyarTheme.charcoal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        _loading
                            ? const CircularProgressIndicator(
                              color: AyarTheme.charcoal,
                            )
                            : Text(
                              'Proceed',
                              style: AyarTheme.body.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 22.h,
                                color: Color(0xFF404040),
                              ),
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
