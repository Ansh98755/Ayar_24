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
    debugPrint('[GOLD WALLET] ═══════════════════════════════════════');
    debugPrint('[GOLD WALLET] Buy Price Per Gram: $buyPricePerGram');
    debugPrint('[GOLD WALLET] Sell Price Per Gram: $sellPricePerGram');
    debugPrint('[GOLD WALLET] Weight Input: $weight');
    debugPrint('[GOLD WALLET] Total Buy Price: $totalBuyPrice');
    debugPrint('[GOLD WALLET] Total Sell Price: $totalSellPrice');
    debugPrint('[GOLD WALLET] Buy Price Formatted: $buyPriceFormatted');
    debugPrint('[GOLD WALLET] Sell Price Formatted: $sellPriceFormatted');
    debugPrint('[GOLD WALLET] Price Increased: $priceIncreased');
    debugPrint('[GOLD WALLET] ═══════════════════════════════════════');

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
          padding: const EdgeInsets.all(12),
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
              padding: const EdgeInsets.only(bottom: 8),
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(12),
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
                  fontSize: 20,
                  height: 18 / 20,
                  letterSpacing: 0,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                balanceText,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  height: 18 / 20,
                  letterSpacing: 0,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF312F30),
              borderRadius: BorderRadius.circular(10),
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
                        fontSize: 24,
                        height: 18 / 24,
                        letterSpacing: 0,
                        color: Colors.white70,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: TextStyle(
                      fontFamily: AyarTheme.primaryFontFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      height: 18 / 24,
                      letterSpacing: 0,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  'gm',
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                    height: 18 / 24,
                    letterSpacing: 0,
                    color: Colors.white,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF312F30),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // Label and Price
          Expanded(
            child: Row(
              children: [
                Text(
                  label,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white.withOpacity(0.7),
                    fontSize:
                        15.sp, // Increased from 13 to 15.sp for better visibility
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  priceFormatted,
                  style: AyarTheme.body.copyWith(
                    fontSize:
                        16.sp, // Increased from 14 to 16.sp for better visibility
                    fontWeight: FontWeight.w700,
                    color: AyarTheme.gold,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  priceIncreased ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: 22,
                  color:
                      priceIncreased
                          ? const Color(0xFF22C55E) // Green for increase
                          : const Color(0xFFEF4444), // Red for decrease
                ),
              ],
            ),
          ),
          // Buy/Sell Button
          SizedBox(
            height: 34,
            width: 80,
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
                      fontSize:
                          16.sp, // Increased from 14 to 16.sp for better visibility
                    ),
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
    final labelStyle = AyarTheme.hint.copyWith(
      color: Colors.white.withOpacity(0.7),
      fontSize: 18.sp, // Increased from 13 to 15.sp for better visibility
      letterSpacing: 0.2,
      height: 1,
    );
    final valueStyle = AyarTheme.body.copyWith(
      fontSize: 15,
      color: Colors.white,
      fontWeight: FontWeight.w500,
      height: 1.35,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF3D3B3F),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Weight | Value
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _InfoColumn(
                      topLabel: 'Weight',
                      topValue: weight,
                      bottomLabel: '',
                      bottomValue: '',
                      labelStyle: labelStyle,
                      valueStyle: valueStyle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _InfoColumn(
                      topLabel: 'Value',
                      topValue: value,
                      bottomLabel: '',
                      bottomValue: '',
                      labelStyle: labelStyle,
                      valueStyle: valueStyle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Row 2: Date & Time | Rate
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _InfoColumn(
                      topLabel: 'Date & Time',
                      topValue: dateTime,
                      bottomLabel: '',
                      bottomValue: '',
                      labelStyle: labelStyle,
                      valueStyle: valueStyle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _InfoColumn(
                      topLabel: 'Rate',
                      topValue: rate,
                      bottomLabel: '',
                      bottomValue: '',
                      labelStyle: labelStyle,
                      valueStyle: valueStyle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Row 3: Status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _InfoColumn(
                      topLabel: 'Status',
                      topValue: status,
                      bottomLabel: '',
                      bottomValue: '',
                      labelStyle: labelStyle,
                      valueStyle: valueStyle,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Status indicator in top-right corner
          Positioned(
            top: 0,
            right: 0,
            child: _StatusIndicator(color: statusColor, icon: statusIcon),
          ),
        ],
      ),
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
