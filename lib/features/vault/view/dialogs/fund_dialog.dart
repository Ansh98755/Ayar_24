import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/vault/controller/vault_controller.dart';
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

class AddFundDialog extends ConsumerStatefulWidget {
  const AddFundDialog({super.key, this.amount, this.onPaymentSuccess});

  final double? amount;
  final VoidCallback? onPaymentSuccess;

  static Future<void> show(
    BuildContext context, {
    required double amount,
    VoidCallback? onPaymentSuccess,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) =>
              AddFundDialog(amount: amount, onPaymentSuccess: onPaymentSuccess),
    );
  }

  @override
  ConsumerState<AddFundDialog> createState() => _AddFundDialogState();
}

class _AddFundDialogState extends ConsumerState<AddFundDialog> {
  bool _loading = false;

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

  Future<void> _submit() async {
    if (_loading) return;
    if (widget.amount == null || widget.amount! <= 0) {
      showApiErrorDialog(context, message: 'Invalid amount');
      return;
    }

    try {
      // Step 1: Check if OTP is required and request if needed
      String? otp;
      final vaultState = ref.read(vaultControllerProvider);
      final enableOtp = vaultState.vault?.enableAddFundOtp ?? true;

      if (enableOtp) {
        otp = await _requestOtp();
        if (!mounted || otp == null || otp.isEmpty) return;
      }

      // Step 2: Call AddFund API with amount and OTP
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [ADD FUND DIALOG] Step 2: Calling AddFund API');
      debugPrint('║ Amount: ${widget.amount}');
      debugPrint('║ OTP length: ${otp?.length ?? 0}');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      setState(() => _loading = true);
      final controller = ref.read(vaultControllerProvider.notifier);
      final response = await controller.addFund(
        amount: widget.amount!,
        otp: otp,
      );

      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [ADD FUND DIALOG] AddFund API response received');
      debugPrint('║ Response: $response');
      debugPrint('║ Success: ${response?.success}');
      debugPrint('║ Message: ${response?.message}');
      debugPrint('║ Payment URL: ${response?.paymentUrl}');
      debugPrint('║ TrackId: ${response?.trackId}');
      debugPrint('║ Transaction ID: ${response?.transactionId}');
      debugPrint('║ Updated Balance: ${response?.updatedBalance}');
      debugPrint('║ Widget mounted: $mounted');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );

      if (mounted) {
        setState(() => _loading = false);

        if (response?.success == true && response?.paymentUrl != null) {
          debugPrint(
            '╔══════════════════════════════════════════════════════════════',
          );
          debugPrint(
            '║ [ADD FUND DIALOG] ✅ AddFund successful, opening payment webview',
          );
          debugPrint('║ Payment URL: ${response!.paymentUrl}');
          debugPrint('║ TrackId: ${response.trackId}');
          debugPrint(
            '╚══════════════════════════════════════════════════════════════',
          );

          // Close the dialog first
          debugPrint('[ADD FUND DIALOG] Closing dialog...');
          Navigator.of(context).pop();
          debugPrint('[ADD FUND DIALOG] Dialog closed');

          // Step 3: Open payment webview
          if (!mounted) {
            debugPrint(
              '[ADD FUND DIALOG] Widget not mounted after dialog close, aborting...',
            );
            return;
          }

          debugPrint('[ADD FUND DIALOG] Navigating to PaymentWebViewScreen...');
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => PaymentWebViewScreen(
                    paymentUrl: response.paymentUrl!,
                    trackId: response.trackId,
                    onPaymentComplete: (success, message) async {
                      debugPrint(
                        '╔══════════════════════════════════════════════════════════════',
                      );
                      debugPrint(
                        '║ [ADD FUND DIALOG] onPaymentComplete callback triggered',
                      );
                      debugPrint('║ Success: $success');
                      debugPrint('║ Message: $message');
                      debugPrint('║ Context mounted: ${context.mounted}');
                      debugPrint(
                        '╚══════════════════════════════════════════════════════════════',
                      );

                      if (success) {
                        debugPrint(
                          '[ADD FUND DIALOG] Payment successful, refreshing vault data...',
                        );

                        // Step 4: Refresh vault data after successful payment
                        // Check if widget is still mounted before using ref
                        if (mounted) {
                          try {
                            await ref
                                .read(vaultControllerProvider.notifier)
                                .load(force: true);
                            debugPrint(
                              '[ADD FUND DIALOG] Vault data refreshed',
                            );
                          } catch (e) {
                            debugPrint(
                              '[ADD FUND DIALOG] Error refreshing vault data: $e',
                            );
                          }
                        } else {
                          debugPrint(
                            '[ADD FUND DIALOG] Widget disposed, skipping vault refresh',
                          );
                        }

                        if (context.mounted) {
                          debugPrint(
                            '[ADD FUND DIALOG] Showing success dialog...',
                          );
                          // Show success dialog with animation
                          await PaymentSuccessDialog.show(
                            context,
                            message:
                                message ?? 'Payment completed successfully',
                          );
                          debugPrint('[ADD FUND DIALOG] Success dialog shown');

                          // Clear input fields if callback provided
                          if (widget.onPaymentSuccess != null) {
                            debugPrint(
                              '[ADD FUND DIALOG] Clearing input fields...',
                            );
                            widget.onPaymentSuccess!();
                          }
                        } else {
                          debugPrint(
                            '[ADD FUND DIALOG] Context not mounted, cannot show dialog',
                          );
                        }
                      } else {
                        debugPrint(
                          '[ADD FUND DIALOG] Payment failed, showing error dialog...',
                        );
                        if (context.mounted) {
                          showApiErrorDialog(
                            context,
                            message: message ?? 'Payment verification failed',
                          );
                          debugPrint('[ADD FUND DIALOG] Error dialog shown');
                        } else {
                          debugPrint(
                            '[ADD FUND DIALOG] Context not mounted, cannot show error dialog',
                          );
                        }
                      }
                    },
                  ),
            ),
          );
          debugPrint(
            '[ADD FUND DIALOG] PaymentWebViewScreen navigation completed',
          );
        } else {
          debugPrint(
            '╔══════════════════════════════════════════════════════════════',
          );
          debugPrint('║ [ADD FUND DIALOG] ❌ AddFund failed or no payment URL');
          debugPrint('║ Success: ${response?.success}');
          debugPrint('║ Payment URL: ${response?.paymentUrl}');
          debugPrint(
            '║ Message: ${response?.message ?? 'Failed to initiate payment'}',
          );
          debugPrint(
            '╚══════════════════════════════════════════════════════════════',
          );

          showApiErrorDialog(
            context,
            message: response?.message ?? 'Failed to initiate payment',
          );
        }
      } else {
        debugPrint(
          '[ADD FUND DIALOG] Widget not mounted, cannot process response',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        final message = e is ApiException ? e.message : 'Error: $e';
        showApiErrorDialog(context, message: message);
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
                    'Add Funds',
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
                child: Row(
                  children: [
                    Text(
                      'Amount: ',
                      style: AyarTheme.body.copyWith(color: Colors.white70),
                    ),
                    Text(
                      '${widget.amount?.toStringAsFixed(3) ?? '0.000'} KD',
                      style: AyarTheme.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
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
                            'Proceed',
                            style: AyarTheme.body.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 24,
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

class WithdrawFundDialog extends ConsumerStatefulWidget {
  const WithdrawFundDialog({
    super.key,
    required this.amount,
    this.availableBalance,
  });

  final double amount;
  final double? availableBalance;

  static Future<void> show(
    BuildContext context, {
    required double amount,
    double? availableBalance,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => WithdrawFundDialog(
            amount: amount,
            availableBalance: availableBalance,
          ),
    );
  }

  @override
  ConsumerState<WithdrawFundDialog> createState() => _WithdrawFundDialogState();
}

class _WithdrawFundDialogState extends ConsumerState<WithdrawFundDialog> {
  Map<String, dynamic>? _selectedBankAccount;
  List<Map<String, dynamic>> _bankAccounts = [];
  bool _loading = false;
  bool _loadingBanks = false;

  @override
  void initState() {
    super.initState();
    _loadBankAccounts();
  }

  Future<void> _loadBankAccounts() async {
    debugPrint('[WITHDRAW DIALOG] Loading bank accounts...');
    setState(() => _loadingBanks = true);
    final controller = ref.read(vaultControllerProvider.notifier);
    final accounts = await controller.getBankAccounts();
    debugPrint(
      '[WITHDRAW DIALOG] Bank accounts loaded: ${accounts.length} accounts',
    );
    for (int i = 0; i < accounts.length; i++) {
      debugPrint('[WITHDRAW DIALOG] Account $i: ${accounts[i]}');
    }
    if (mounted) {
      setState(() {
        _loadingBanks = false;
        _bankAccounts = accounts;
        // Select the default bank account (first one or one marked as default)
        if (_bankAccounts.isNotEmpty) {
          // Check if any account is marked as default
          final defaultAccount = _bankAccounts.firstWhere(
            (acc) => acc['IsDefault'] == true || acc['isDefault'] == true,
            orElse: () => _bankAccounts.first,
          );
          _selectedBankAccount = defaultAccount;
          debugPrint(
            '[WITHDRAW DIALOG] Selected default account: $_selectedBankAccount',
          );
        }
      });
    }
  }

  Future<String?> _requestOtp() async {
    debugPrint('[WITHDRAW DIALOG] Requesting OTP...');
    setState(() => _loading = true);
    try {
      final repo = ref.read(vaultRepositoryProvider);
      final response = await repo.sendVaultOtp();
      debugPrint(
        '[WITHDRAW DIALOG] OTP Response: Success=${response.success}, Message=${response.message}',
      );
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'OTP sent successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[WITHDRAW DIALOG] OTP Request Error: $e');
      debugPrint('[WITHDRAW DIALOG] Stack trace: $stackTrace');
      if (mounted) {
        setState(() => _loading = false);
        showApiErrorDialog(context, message: 'Failed to send OTP: $e');
      }
      return null;
    }
    if (!mounted) return null;
    debugPrint('[WITHDRAW DIALOG] Showing OTP input dialog...');
    final otp = await OtpInputDialog.show(
      context,
      message: 'Please enter the OTP to proceed with withdrawal.',
    );
    debugPrint(
      '[WITHDRAW DIALOG] OTP entered: ${otp != null ? '${otp.length} digits' : 'cancelled'}',
    );
    return otp;
  }

  void _navigateToAddBankAccount() {
    Navigator.of(context).pop();
    // Navigate to profile/bank account settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please add a bank account in your profile settings.'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<void> _showSuccessDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 24,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AyarTheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 24,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Success Icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    'Request Submitted',
                    textAlign: TextAlign.center,
                    style: AyarTheme.title.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Message
                  Text(
                    'Withdraw request is submitted successfully.',
                    textAlign: TextAlign.center,
                    style: AyarTheme.body.copyWith(
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Amount
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${widget.amount.toStringAsFixed(3)} KD',
                      style: AyarTheme.title.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AyarTheme.gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Done Button
                  SizedBox(
                    width: 160,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AyarTheme.gold,
                        foregroundColor: AyarTheme.charcoal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        'Done',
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

  Future<void> _submit() async {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [WITHDRAW DIALOG] Submit initiated');
    debugPrint('║ Amount: ${widget.amount}');
    debugPrint('║ Available Balance: ${widget.availableBalance}');
    debugPrint('║ Selected Bank Account: $_selectedBankAccount');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    if (_selectedBankAccount == null) {
      debugPrint('[WITHDRAW DIALOG] Error: No bank account selected');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a bank account'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (widget.amount <= 0) {
      debugPrint('[WITHDRAW DIALOG] Error: Invalid amount (${widget.amount})');
      showApiErrorDialog(context, message: 'Invalid amount');
      return;
    }

    if (widget.availableBalance != null &&
        widget.amount > widget.availableBalance!) {
      debugPrint('[WITHDRAW DIALOG] Error: Insufficient balance');
      showApiErrorDialog(
        context,
        message:
            'Insufficient balance. Available: ${widget.availableBalance!.toStringAsFixed(3)} KD',
      );
      return;
    }

    try {
      // Step 1: Check if OTP is required and request if needed
      String? otp;
      final vaultState = ref.read(vaultControllerProvider);
      final enableOtp = vaultState.vault?.enableWithdrawFundOtp ?? true;

      if (enableOtp) {
        debugPrint('[WITHDRAW DIALOG] Step 1: Requesting OTP...');
        otp = await _requestOtp();
        if (!mounted) {
          debugPrint('[WITHDRAW DIALOG] Widget not mounted after OTP request');
          return;
        }
        if (otp == null || otp.isEmpty) {
          debugPrint('[WITHDRAW DIALOG] OTP is null or empty, aborting');
          return;
        }
        debugPrint('[WITHDRAW DIALOG] OTP received: ${otp.length} digits');
      } else {
        debugPrint(
          '[WITHDRAW DIALOG] OTP verification disabled, proceeding without OTP',
        );
      }

      // Step 2: Extract bank account ID
      final bankAccountId =
          _selectedBankAccount?['Id'] ?? _selectedBankAccount?['id'];
      debugPrint(
        '[WITHDRAW DIALOG] Bank Account ID extracted: $bankAccountId (type: ${bankAccountId.runtimeType})',
      );

      // Ensure bankAccountId is an int
      int? parsedBankAccountId;
      if (bankAccountId is int) {
        parsedBankAccountId = bankAccountId;
      } else if (bankAccountId is String) {
        parsedBankAccountId = int.tryParse(bankAccountId);
      } else if (bankAccountId != null) {
        parsedBankAccountId = int.tryParse(bankAccountId.toString());
      }
      debugPrint(
        '[WITHDRAW DIALOG] Parsed Bank Account ID: $parsedBankAccountId',
      );

      // Step 3: Call WithdrawFund API
      debugPrint('[WITHDRAW DIALOG] Step 2: Calling WithdrawFund API...');
      debugPrint('[WITHDRAW DIALOG] Request params:');
      debugPrint('  - Amount: ${widget.amount}');
      debugPrint('  - BankAccountId: $parsedBankAccountId');
      debugPrint('  - OTP length: ${otp?.length ?? 0}');

      setState(() => _loading = true);
      final controller = ref.read(vaultControllerProvider.notifier);
      final response = await controller.withdrawFund(
        amount: widget.amount,
        bankAccountId: parsedBankAccountId,
        otp: otp,
      );

      debugPrint('[WITHDRAW DIALOG] API Response received:');
      debugPrint('  - Response: $response');
      debugPrint('  - Success: ${response?.success}');
      debugPrint('  - Message: ${response?.message}');

      if (mounted) {
        setState(() => _loading = false);

        if (response?.success == true) {
          debugPrint('[WITHDRAW DIALOG] Withdrawal successful!');
          // Close the bottom sheet
          Navigator.of(context).pop();

          // Step 3: Show success dialog
          if (context.mounted) {
            debugPrint('[WITHDRAW DIALOG] Showing success dialog...');
            await _showSuccessDialog();
          }

          // Step 4: Refresh vault data and transactions
          debugPrint('[WITHDRAW DIALOG] Refreshing vault data...');
          await ref.read(vaultControllerProvider.notifier).load(force: true);
          debugPrint('[WITHDRAW DIALOG] Vault data refreshed');
        } else {
          debugPrint(
            '[WITHDRAW DIALOG] Withdrawal failed: ${response?.message}',
          );
          showApiErrorDialog(
            context,
            message: response?.message ?? 'Failed to withdraw funds',
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint(
        '╔══════════════════════════════════════════════════════════════',
      );
      debugPrint('║ [WITHDRAW DIALOG] Exception caught!');
      debugPrint('║ Error: $e');
      debugPrint('║ Stack trace: $stackTrace');
      debugPrint(
        '╚══════════════════════════════════════════════════════════════',
      );
      if (mounted) {
        setState(() => _loading = false);
        final message = e is ApiException ? e.message : 'Error: $e';
        showApiErrorDialog(context, message: message);
      }
    }
  }

  bool _isDefaultAccount(Map<String, dynamic> account) {
    return account['IsDefault'] == true || account['isDefault'] == true;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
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
              // Header
              Row(
                children: [
                  Text(
                    'Withdraw Funds',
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

              // Available Balance
              if (widget.availableBalance != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        color: AyarTheme.gold,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Available Balance:',
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 24,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${widget.availableBalance!.toStringAsFixed(3)} KD',
                        style: AyarTheme.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AyarTheme.gold,
                          fontSize: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Withdrawal Amount
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F2C31),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Text(
                      'Withdraw Amount:',
                      style: AyarTheme.body.copyWith(
                        color: Colors.white70,
                        fontSize: 24,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${widget.amount.toStringAsFixed(3)} KD',
                      style: AyarTheme.body.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
              ),

              // Bank Accounts Section
              const SizedBox(height: 24),
              Text(
                'Select Bank Account',
                style: AyarTheme.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 12),

              if (_loadingBanks)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: const Center(
                    child: CircularProgressIndicator(color: AyarTheme.gold),
                  ),
                )
              else if (_bankAccounts.isEmpty)
                // No Bank Account - Prompt to Add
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
                        Icons.account_balance_outlined,
                        color: Colors.orange.shade300,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Bank Account Found',
                        style: AyarTheme.body.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please add a bank account in your profile to proceed with withdrawal.',
                        textAlign: TextAlign.center,
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _navigateToAddBankAccount,
                          icon: const Icon(Icons.add),
                          label: Text(
                            'Add Bank Account',
                            style: AyarTheme.body.copyWith(fontSize: 24),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AyarTheme.gold,
                            side: const BorderSide(color: AyarTheme.gold),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Bank Account List
                ...List.generate(_bankAccounts.length, (index) {
                  final account = _bankAccounts[index];
                  final bankName =
                      account['BankName'] ??
                      account['bankName'] ??
                      'Unknown Bank';
                  final accountNumber =
                      account['AccountNumber'] ??
                      account['accountNumber'] ??
                      '';
                  final iban = account['IBAN'] ?? account['iban'] ?? '';
                  final isSelected = _selectedBankAccount == account;
                  final isDefault = _isDefaultAccount(account) || index == 0;

                  // Mask account number
                  final maskedNumber =
                      accountNumber.length > 4
                          ? '****${accountNumber.substring(accountNumber.length - 4)}'
                          : accountNumber;

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < _bankAccounts.length - 1 ? 10 : 0,
                    ),
                    child: InkWell(
                      onTap:
                          () => setState(() => _selectedBankAccount = account),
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
                                    : Colors.white.withOpacity(0.1),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Bank Icon
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.account_balance,
                                color:
                                    isSelected
                                        ? AyarTheme.gold
                                        : Colors.white70,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Bank Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          bankName,
                                          style: AyarTheme.body.copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 18,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isDefault) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AyarTheme.gold.withOpacity(
                                              0.2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            'Default',
                                            style: AyarTheme.body.copyWith(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AyarTheme.gold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    maskedNumber,
                                    style: AyarTheme.body.copyWith(
                                      color: Colors.white54,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (iban.isNotEmpty) ...[
                                    const SizedBox(height: 1),
                                    Text(
                                      'IBAN: ${iban.length > 10 ? '${iban.substring(0, 6)}...${iban.substring(iban.length - 4)}' : iban}',
                                      style: AyarTheme.body.copyWith(
                                        color: Colors.white38,
                                        fontSize: 16,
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

              // Proceed Button
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      (_loading || _loadingBanks || _bankAccounts.isEmpty)
                          ? null
                          : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AyarTheme.gold,
                    foregroundColor: AyarTheme.charcoal,
                    disabledBackgroundColor: AyarTheme.gold.withOpacity(0.3),
                    disabledForegroundColor: AyarTheme.charcoal.withOpacity(
                      0.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child:
                      _loading
                          ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AyarTheme.charcoal,
                              strokeWidth: 2.5,
                            ),
                          )
                          : Text(
                            'Proceed',
                            style: AyarTheme.body.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 24,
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
