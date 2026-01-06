import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/features/vault/model/vault_models.dart';
import 'package:ayar_app/features/vault/repository/vault_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/otp_input_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SellMetalDialog extends ConsumerStatefulWidget {
  const SellMetalDialog({
    super.key,
    required this.metalType,
    required this.sellPricePerGram,
    required this.sellPriceFormatted,
    required this.weight,
    required this.totalAmount,
    this.availableBalance,
  });

  final String metalType; // 'Gold' or 'Silver'
  final double sellPricePerGram;
  final String sellPriceFormatted;
  final double weight;
  final double totalAmount;
  final double? availableBalance;

  static Future<void> show(
    BuildContext context, {
    required String metalType,
    required double sellPricePerGram,
    required String sellPriceFormatted,
    required double weight,
    required double totalAmount,
    double? availableBalance,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SellMetalDialog(
        metalType: metalType,
        sellPricePerGram: sellPricePerGram,
        sellPriceFormatted: sellPriceFormatted,
        weight: weight,
        totalAmount: totalAmount,
        availableBalance: availableBalance,
      ),
    );
  }

  @override
  ConsumerState<SellMetalDialog> createState() => _SellMetalDialogState();
}

class _SellMetalDialogState extends ConsumerState<SellMetalDialog> {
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

    if (widget.weight <= 0) {
      showApiErrorDialog(context, message: 'Invalid weight');
      return;
    }

    if (widget.availableBalance != null && widget.weight > widget.availableBalance!) {
      showApiErrorDialog(
        context,
        message: 'Insufficient balance. Available: ${widget.availableBalance!.toStringAsFixed(3)} gm',
      );
      return;
    }

    try {
      // Step 1: Request OTP
      final otp = await _requestOtp();
      if (!mounted || otp == null || otp.isEmpty) return;

      // Step 2: Call Sell API with weight and OTP
      setState(() => _loading = true);
      final controller = ref.read(vaultControllerProvider.notifier);
      VaultApiResponse? response;

      if (widget.metalType.toLowerCase() == 'gold') {
        response = await controller.sellGold(
          weight: widget.weight,
          otp: otp,
        );
      } else {
        response = await controller.sellSilver(
          weight: widget.weight,
          otp: otp,
        );
      }

      if (mounted) {
        setState(() => _loading = false);
        if (response?.success == true) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response?.message ?? '${widget.metalType} sold successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Refresh vault data
          ref.read(vaultControllerProvider.notifier).load(force: true);
        } else {
          showApiErrorDialog(
            context,
            message: response?.message ?? 'Failed to sell ${widget.metalType}',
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
                    'Sell ${widget.metalType}',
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
                      child: const Icon(Icons.close, color: Colors.white70, size: 16),
                    ),
                  ),
                ],
              ),
              if (widget.availableBalance != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Available Balance: ${widget.availableBalance!.toStringAsFixed(3)} gm',
                  style: AyarTheme.body.copyWith(color: Colors.white70),
                ),
              ],
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                          style: AyarTheme.body.copyWith(fontWeight: FontWeight.w700),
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
                          widget.sellPriceFormatted,
                          style: AyarTheme.body.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'You will receive:',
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
                  child: _loading
                      ? const CircularProgressIndicator(color: AyarTheme.charcoal)
                      : Text(
                          'Sell ${widget.metalType}',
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
