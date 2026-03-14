import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/features/vault/model/vault_models.dart';
import 'package:ayar_app/features/vault/utils/vault_kyc_validator.dart';
import 'package:ayar_app/features/vault/view/dialogs/buy_metal_dialog.dart';
import 'package:ayar_app/features/vault/view/dialogs/sell_metal_dialog.dart';
import 'package:ayar_app/features/vault/view/widgets/vault_section_scaffold.dart';
import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GoldWalletScreen extends ConsumerStatefulWidget {
  const GoldWalletScreen({super.key});

  @override
  ConsumerState<GoldWalletScreen> createState() => _GoldWalletScreenState();
}

class _GoldWalletScreenState extends ConsumerState<GoldWalletScreen> {
  TransactionsResponse? _transactions;
  bool _loading = false;
  bool _refreshingTransactions = false;
  bool _hasLoadedTransactions = false;
  final _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGoldWalletData();
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _refreshTransactions() async {
    if (_refreshingTransactions) return;
    _refreshingTransactions = true;
    try {
      final controller = ref.read(vaultControllerProvider.notifier);
      final transactions = await controller.loadTransactions(
        walletTypeId: 2,
        pageIndex: 0,
        pageSize: 10,
      );
      if (mounted) {
        setState(() {
          _transactions = transactions;
          _hasLoadedTransactions = true;
        });
      }
    } finally {
      _refreshingTransactions = false;
    }
  }

  Future<void> _loadGoldWalletData() async {
    if (_loading) return;
    setState(() => _loading = true);
    final controller = ref.read(vaultControllerProvider.notifier);
    try {
      await controller.load(force: true);
      final transactions = await controller.loadTransactions(
        walletTypeId: 2, // Gold wallet
        pageIndex: 0,
        pageSize: 10,
      );
      if (mounted) {
        setState(() {
          _transactions = transactions;
          _hasLoadedTransactions = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  double _getWeight() {
    final text = _weightController.text.trim();
    if (text.isEmpty) return 0;
    return double.tryParse(text) ?? 0;
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _showTier3VerificationDialog() async {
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
            'Tier 3 Verification Required',
            style: AyarTheme.title.copyWith(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To buy or sell gold/silver in the vault, you need to complete Tier 3 verification.',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize:
                      16.sp, // Increased from 14 to 16.sp for better visibility
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please complete your Tier 3 verification in the Profile section to continue.',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize:
                      16.sp, // Increased from 14 to 16.sp for better visibility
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
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _onBuyTap({
    required double weight,
    required double buyPricePerGram,
    required String buyPriceFormatted,
  }) async {
    if (weight <= 0) {
      _showValidationError('Please enter weight to buy');
      return;
    }

    final kycData = await fetchKycStatus(ref);
    if (!mounted) return;
    if (kycData == null || !kycData.tier3Approved) {
      await _showTier3VerificationDialog();
      return;
    }

    final totalAmount = weight * buyPricePerGram;
    BuyMetalDialog.show(
      context,
      metalType: 'Gold',
      buyPricePerGram: buyPricePerGram,
      buyPriceFormatted: buyPriceFormatted,
      weight: weight,
      totalAmount: totalAmount,
      onPaymentSuccess: () {
        _weightController.clear();
      },
    );
  }

  Future<void> _onSellTap({
    required double weight,
    required double sellPricePerGram,
    required String sellPriceFormatted,
    required double? availableBalance,
  }) async {
    if (weight <= 0) {
      _showValidationError('Please enter weight to sell');
      return;
    }
    if (availableBalance != null && weight > availableBalance) {
      _showValidationError(
        'Insufficient balance. Available: ${availableBalance.toStringAsFixed(3)} gm',
      );
      return;
    }

    final kycData = await fetchKycStatus(ref);
    if (!mounted) return;
    if (kycData == null || !kycData.tier3Approved) {
      await _showTier3VerificationDialog();
      return;
    }

    final totalAmount = weight * sellPricePerGram;
    SellMetalDialog.show(
      context,
      metalType: 'Gold',
      sellPricePerGram: sellPricePerGram,
      sellPriceFormatted: sellPriceFormatted,
      weight: weight,
      totalAmount: totalAmount,
      availableBalance: availableBalance,
      onSellSuccess: () {
        _weightController.clear();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultControllerProvider);
    ref.listen<int>(refreshCountdownProvider, (previous, next) {
      if (previous == null) return;
      if (next == AyarSizes.refreshCountdownSecs && previous != next) {
        _loadGoldWalletData();
      }
    });
    ref.listen<VaultState>(vaultControllerProvider, (previous, next) {
      if (_loading) return;
      if (_refreshingTransactions) return;
      if (!next.hasLoaded) return;
      if (next.vault == null) return;
      if (identical(previous?.vault, next.vault)) return;
      _refreshTransactions();
    });
    final goldWallet = vaultState.vault?.goldWallet;
    final livePrices = vaultState.livePrices;

    final balance =
        goldWallet?.balanceFormatted != null
            ? formatCurrencyForLanguage(context, goldWallet?.balanceFormatted)
            : '0.000 gm';

    // Get metal prices per gram - prioritize live prices for real-time updates
    final buyPricePerGram =
        livePrices?.gold.buyPriceValue ?? goldWallet?.buyPrice ?? 0.0;
    final sellPricePerGram =
        livePrices?.gold.sellPriceValue ?? goldWallet?.sellPrice ?? 0.0;
    final priceIncreased =
        livePrices?.gold.increased ?? goldWallet?.hasPriceIncreased ?? false;

    // Get weight from user input
    final weight = _getWeight();

    // Calculate total prices based on weight input and metal prices from API
    final totalBuyPrice =
        weight > 0 ? weight * buyPricePerGram : buyPricePerGram;
    final totalSellPrice =
        weight > 0 ? weight * sellPricePerGram : sellPricePerGram;

    // Format the calculated prices for display
    final buyPriceFormatted =
        weight > 0
            ? '${totalBuyPrice.toStringAsFixed(3)} KD'
            : (livePrices?.gold.buyPrice ??
                goldWallet?.buyPriceFormatted ??
                '0.000 KD');
    final sellPriceFormatted =
        weight > 0
            ? '${totalSellPrice.toStringAsFixed(3)} KD'
            : (livePrices?.gold.sellPrice ??
                goldWallet?.sellPriceFormatted ??
                '0.000 KD');

    // Debug logging for prices
    debugPrint('[GOLD WALLET] â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');
    debugPrint('[GOLD WALLET] Buy Price Per Gram: $buyPricePerGram');
    debugPrint('[GOLD WALLET] Sell Price Per Gram: $sellPricePerGram');
    debugPrint('[GOLD WALLET] Weight Input: $weight');
    debugPrint('[GOLD WALLET] Total Buy Price: $totalBuyPrice');
    debugPrint('[GOLD WALLET] Total Sell Price: $totalSellPrice');
    debugPrint('[GOLD WALLET] Buy Price Formatted: $buyPriceFormatted');
    debugPrint('[GOLD WALLET] Sell Price Formatted: $sellPriceFormatted');
    debugPrint('[GOLD WALLET] Price Increased: $priceIncreased');
    debugPrint('[GOLD WALLET] â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');

    final transactions = _transactions?.transactions ?? [];

    return VaultSectionScaffold(
      title: context.tr('Gold Wallet'),
      onRefresh: _loadGoldWalletData,
      children: [
        _GoldBalanceCard(
          title: 'Gold Balance',
          balanceText: balance,
          weightController: _weightController,
          onWeightChanged: () => setState(() {}),
        ),
        const SizedBox(height: 14),
        // Price Actions Container (wraps both Buy and Sell)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF404040),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Buy Price Row
              _PriceActionCard(
                label: 'Buy Price',
                priceFormatted: buyPriceFormatted,
                priceIncreased: priceIncreased,
                buttonLabel: 'Buy',
                buttonFilled: true,
                onTap:
                    () => _onBuyTap(
                      weight: weight,
                      buyPricePerGram: buyPricePerGram,
                      buyPriceFormatted: buyPriceFormatted,
                    ),
              ),
              const SizedBox(height: 8),
              // Sell Price Row
              _PriceActionCard(
                label: 'Sell Price',
                priceFormatted: sellPriceFormatted,
                priceIncreased: priceIncreased,
                buttonLabel: 'Sell',
                buttonFilled: false,
                onTap:
                    () => _onSellTap(
                      weight: weight,
                      sellPricePerGram: sellPricePerGram,
                      sellPriceFormatted: sellPriceFormatted,
                      availableBalance: goldWallet?.balance,
                    ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        Divider(
          color: Color(0xFF4D4D4D),
          height: 1,      // The vertical space the divider takes
          thickness: 1,   // The actual line thickness
          indent: 0,      // Start at the very edge
          endIndent: 0,   // End at the very edge
        ),
        SizedBox(height: 16.h),
        _SectionTitle('Transactions'),
        const SizedBox(height: 8),
        // Show shimmer while loading initially
        if (!_hasLoadedTransactions && _loading)
          ..._buildTransactionShimmers()
        else if (transactions.isEmpty)
          _buildEmptyState(context)
        else
          ...transactions.map(
            (tx) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _TradeTransactionCard.fromTransaction(tx),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildTransactionShimmers() {
    return List.generate(
      3,
      (index) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AyarShimmer.box(height: 140, radius: BorderRadius.circular(18)),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('No transactions found'),
            style: AyarTheme.body.copyWith(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your gold transaction history will appear here',
            style: AyarTheme.body.copyWith(
              color: Colors.white.withOpacity(0.4),
              fontSize:
                  16.sp, // Increased from 14 to 16.sp for better visibility
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _GoldBalanceCard extends StatelessWidget {
  const _GoldBalanceCard({
    required this.title,
    required this.balanceText,
    required this.weightController,
    required this.onWeightChanged,
  });

  final String title;
  final String balanceText;
  final TextEditingController weightController;
  final VoidCallback onWeightChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 20.h,
                  height: 18 / 20,
                  letterSpacing: 0,
                  color: Color(0xFF9C9C9C),
                ),
              ),
              const Spacer(),
              Text(
                balanceText,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 28.h,
                  height: 18 / 20,
                  letterSpacing: 0,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 58.h,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF312F30),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => onWeightChanged(),
                    decoration: InputDecoration(
                      hintText: '0.000',
                      hintStyle: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: 24.h,
                        height: 18 / 24,
                        letterSpacing: 0,
                        color: Color(0xFF9C9C9C),
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: TextStyle(
                      fontFamily: AyarTheme.primaryFontFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: 24.h,
                      height: 18 / 24,
                      letterSpacing: 0,
                      color: Color(0xFF9C9C9C),
                    ),
                  ),
                ),
                Text(
                  'gm',
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 24.h,
                    height: 18 / 24,
                    letterSpacing: 0,
                    color: Color(0xFF9C9C9C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceActionCard extends StatelessWidget {
  const _PriceActionCard({
    required this.label,
    required this.priceFormatted,
    required this.priceIncreased,
    required this.buttonLabel,
    this.buttonFilled = true,
    this.onTap,
  });

  final String label;
  final String priceFormatted;
  final bool priceIncreased;
  final String buttonLabel;
  final bool buttonFilled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // The Price Info Container
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(minHeight: 64.h),
            decoration: BoxDecoration(
              color: const Color(0xFF312F30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AyarTheme.body.copyWith(
                            color: const Color(0xFF9C9C9C),
                            fontSize: 20.h,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  priceFormatted,
                                  style: AyarTheme.body.copyWith(
                                    fontSize: 34.h,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFBE896),
                                  ),
                                ),
                                Icon(
                                  priceIncreased
                                      ? Icons.arrow_drop_up
                                      : Icons.arrow_drop_down,
                                  size: 26,
                                  color:
                                      priceIncreased
                                          ? const Color(
                                            0xFF22C55E,
                                          ) // Green for increase
                                          : const Color(
                                            0xFFEF4444,
                                          ), // Red for decrease
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 12.w),

        // The Action Button
        SizedBox(
          height: 50.h,
          width: 120.w,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: buttonFilled ? AyarTheme.gold : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AyarTheme.gold, width: 1.2),
              ),
              child: Center(
                child: Text(
                  buttonLabel,
                  style: AyarTheme.body.copyWith(
                    color: buttonFilled ? AyarTheme.charcoal : Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 20.h,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class _TradeTransactionCard extends StatelessWidget {
  const _TradeTransactionCard({
    required this.weight,
    required this.value,
    required this.rate,
    required this.dateTime,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
  });

  factory _TradeTransactionCard.fromTransaction(WalletTransactionDto tx) {
    // Parse date/time and combine them like fund transactions
    String dateTimeStr = 'N/A';
    if (tx.createdOn != null && tx.createdOn!.isNotEmpty) {
      try {
        DateTime? txDate;
        final dateString = tx.createdOn!.trim();

        // Try parsing with different formats
        try {
          txDate = DateTime.parse(dateString);
        } catch (e) {
          // Try ISO 8601 with timezone
          try {
            txDate = DateTime.parse(dateString.replaceAll('Z', '+00:00'));
          } catch (e2) {
            // Try parsing as timestamp (Unix timestamp)
            if (dateString.contains(RegExp(r'^\d+$'))) {
              final timestamp = int.tryParse(dateString);
              if (timestamp != null) {
                if (timestamp > 1000000000000) {
                  txDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                } else {
                  txDate = DateTime.fromMillisecondsSinceEpoch(
                    timestamp * 1000,
                  );
                }
              }
            }
          }
        }

        if (txDate != null) {
          final hour = txDate.hour;
          final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
          final amPm = hour >= 12 ? 'PM' : 'AM';
          dateTimeStr =
              '${txDate.day.toString().padLeft(2, '0')}/${txDate.month.toString().padLeft(2, '0')}/${txDate.year} ${hour12.toString().padLeft(2, '0')}:${txDate.minute.toString().padLeft(2, '0')}:${txDate.second.toString().padLeft(2, '0')} $amPm';
        } else {
          debugPrint('Failed to parse date: $dateString');
          dateTimeStr = dateString;
        }
      } catch (e) {
        debugPrint('Error parsing date ${tx.createdOn}: $e');
        dateTimeStr = tx.createdOn ?? 'N/A';
      }
    }

    // Weight (quantity)
    final weight =
        tx.quantity != null
            ? '${tx.quantity! >= 0 ? '+' : ''}${tx.quantity!.toStringAsFixed(2)} Grams'
            : '0.00 Grams';

    // Value (transaction amount)
    final value =
        tx.transactionAmount != null
            ? '${tx.transactionAmount!.toStringAsFixed(3)} KD'
            : '0.000 KD';

    // Rate (metal rate)
    final rate =
        tx.metalRate != null
            ? '${tx.metalRate!.toStringAsFixed(3)} KD'
            : '0.000 KD';

    // Status
    final status = tx.status ?? 'Pending';
    Color statusColor;
    IconData statusIcon;
    if (status.toLowerCase().contains('success') ||
        status.toLowerCase().contains('completed') ||
        status.toLowerCase().contains('purchase successful')) {
      statusColor = const Color(0xFF22C55E);
      statusIcon = Icons.add;
    } else if (status.toLowerCase().contains('failed') ||
        status.toLowerCase().contains('rejected')) {
      statusColor = const Color(0xFFEF4444);
      statusIcon = Icons.remove;
    } else {
      statusColor = const Color(0xFFFACC15);
      statusIcon = Icons.priority_high_rounded;
    }

    return _TradeTransactionCard(
      weight: weight,
      value: value,
      rate: rate,
      dateTime: dateTimeStr,
      status: status,
      statusColor: statusColor,
      statusIcon: statusIcon,
    );
  }

  final String weight;
  final String value;
  final String rate;
  final String dateTime;
  final String status;
  final Color statusColor;
  final IconData statusIcon;

  @override
  Widget build(BuildContext context) {
    // Keep your existing styles
    final labelStyle = AyarTheme.hint.copyWith(
      color: const Color(0xFFC1C1C1),
      fontSize: 16.h, // Adjusted slightly for 3-column fit
      fontWeight: FontWeight.w400,
    );
    final valueStyle = AyarTheme.body.copyWith(
      fontSize: 20.h, // Adjusted for 3-column fit
      color: Colors.white,
      fontWeight: FontWeight.w400,
    );

    // Split your combined dateTime string for the layout
    // Assuming format: "DD/MM/YYYY HH:MM:SS AM/PM"
    List<String> dateTimeParts = dateTime.split(' ');
    String dateOnly = dateTimeParts.isNotEmpty ? dateTimeParts[0] : '';
    String timeOnly = dateTimeParts.length > 1 ? "${dateTimeParts[1]} ${dateTimeParts[2]}" : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Row 1: Weight, Value, Rate + Icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _SimpleInfo(label: 'Weight', value: weight, lStyle: labelStyle, vStyle: valueStyle)),
              Expanded(child: _SimpleInfo(label: 'Value', value: value, lStyle: labelStyle, vStyle: valueStyle)),
              Expanded(child: _SimpleInfo(label: 'Rate', value: rate, lStyle: labelStyle, vStyle: valueStyle)),
              SizedBox(
                width: 40,
                child: Align(
                  alignment: Alignment.topRight,
                  child: _StatusIndicator(color: statusColor, icon: statusIcon),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _SimpleInfo(label: 'Time', value: timeOnly, lStyle: labelStyle, vStyle: valueStyle)),
              Expanded(child: _SimpleInfo(label: 'Date', value: dateOnly, lStyle: labelStyle, vStyle: valueStyle)),
              Expanded(
                  flex: 1,
                  child: _SimpleInfo(label: 'Status', value: status, lStyle: labelStyle, vStyle: valueStyle)
              ),
              const SizedBox(width: 40), // Spacer to match the icon width above
            ],
          ),
        ],
      ),
    );
  }
}

class _SimpleInfo extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle lStyle;
  final TextStyle vStyle;

  const _SimpleInfo({required this.label, required this.value, required this.lStyle, required this.vStyle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: lStyle.copyWith(height: 1.0)),
        Text(value, style: vStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(context.tr(text), style: AyarTheme.title);
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({
    required this.topLabel,
    required this.topValue,
    required this.bottomLabel,
    required this.bottomValue,
    required this.labelStyle,
    required this.valueStyle,
  });

  final String topLabel;
  final String topValue;
  final String bottomLabel;
  final String bottomValue;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(topLabel, style: labelStyle),
        const SizedBox(height: 2),
        Text(topValue, style: valueStyle),
        if (bottomLabel.isNotEmpty || bottomValue.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(bottomLabel, style: labelStyle),
          const SizedBox(height: 4),
          Text(bottomValue, style: valueStyle),
        ],
      ],
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      width: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.2),
      ),
      child: Icon(icon, size: 12, color: color),
    );
  }
}
