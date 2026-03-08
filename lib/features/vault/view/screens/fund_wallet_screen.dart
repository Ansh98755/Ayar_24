import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/features/vault/model/vault_models.dart';
import 'package:ayar_app/features/vault/utils/vault_kyc_validator.dart';
import 'package:ayar_app/features/vault/view/dialogs/fund_dialog.dart';
import 'package:ayar_app/features/vault/view/widgets/vault_section_scaffold.dart';
import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FundWalletScreen extends ConsumerStatefulWidget {
  const FundWalletScreen({super.key});

  @override
  ConsumerState<FundWalletScreen> createState() => _FundWalletScreenState();
}

class _FundWalletScreenState extends ConsumerState<FundWalletScreen> {
  TransactionsResponse? _transactions;
  bool _loading = false;
  bool _refreshingTransactions = false;
  bool _hasLoadedTransactions = false; // Track if we've loaded at least once
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFundWalletData();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _refreshTransactions() async {
    if (_refreshingTransactions) return;
    _refreshingTransactions = true;
    try {
      final controller = ref.read(vaultControllerProvider.notifier);
      final transactions = await controller.loadTransactions(
        walletTypeId: 1,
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

  Future<void> _loadFundWalletData() async {
    if (_loading) return;
    setState(() => _loading = true);
    final controller = ref.read(vaultControllerProvider.notifier);
    try {
      await controller.load(force: true);
      final transactions = await controller.loadTransactions(
        walletTypeId: 1, // Cash wallet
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

  Future<void> _showTier3VerificationDialog() async {
    if (!mounted) return;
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
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To add or withdraw funds in the vault, you need to complete Tier 3 verification.',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please complete your Tier 3 verification in the Profile section to continue.',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize: 18,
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

  Future<void> _onAddFundTap() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final kycData = await fetchKycStatus(ref);
    if (!mounted) return;
    if (kycData == null || !kycData.tier3Approved) {
      await _showTier3VerificationDialog();
      return;
    }
    AddFundDialog.show(
      context,
      amount: amount,
      onPaymentSuccess: () {
        _amountController.clear();
      },
    );
  }

  Future<void> _onWithdrawTap() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final vaultState = ref.read(vaultControllerProvider);
    final cashWallet = vaultState.vault?.cashWallet;
    if (cashWallet?.balance != null && amount > cashWallet!.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Insufficient balance. Available: ${cashWallet.balance.toStringAsFixed(3)} KD',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final kycData = await fetchKycStatus(ref);
    if (!mounted) return;
    if (kycData == null || !kycData.tier3Approved) {
      await _showTier3VerificationDialog();
      return;
    }
    WithdrawFundDialog.show(
      context,
      amount: amount,
      availableBalance: cashWallet?.balance,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultControllerProvider);
    ref.listen<int>(refreshCountdownProvider, (previous, next) {
      if (previous == null) return;
      if (next == AyarSizes.refreshCountdownSecs && previous != next) {
        _loadFundWalletData();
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
    final cashWallet = vaultState.vault?.cashWallet;
    final balance =
        cashWallet?.balanceFormatted != null
            ? formatCurrencyForLanguage(context, cashWallet?.balanceFormatted)
            : '0.000 KWD';

    final transactions = _transactions?.transactions ?? [];

    return VaultSectionScaffold(
      title: context.tr('Fund Wallet'),
      onRefresh: _loadFundWalletData,
      children: [
        _FundBalanceCard(
          amountLabel: 'Balance',
          amountText: balance,
          amountController: _amountController,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _WalletActionButton(
                label: 'Add Funds',
                filled: false,
                onTap: () => _onAddFundTap(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _WalletActionButton(
                label: 'Withdraw',
                filled: true,
                onTap: () => _onWithdrawTap(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Divider(
          color: Color(0xFF4D4D4D),
          height: 1,      // The vertical space the divider takes
          thickness: 1,   // The actual line thickness
          indent: 0,      // Start at the very edge
          endIndent: 0,   // End at the very edge
        ),
        SizedBox(height: 8),
        _SectionTitle('Transactions'),
        const SizedBox(height: 12),
        // Show shimmer while loading initially
        if (!_hasLoadedTransactions && _loading)
          ..._buildTransactionShimmers()
        else if (transactions.isEmpty)
          _buildEmptyState(context)
        else
          ...transactions.map(
            (tx) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FundTransactionCard.fromTransaction(tx),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildTransactionShimmers() {
    return List.generate(
      3,
      (index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AyarShimmer.box(height: 100, radius: BorderRadius.circular(18)),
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
            'Your transaction history will appear here',
            style: AyarTheme.body.copyWith(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FundBalanceCard extends StatelessWidget {
  const _FundBalanceCard({
    required this.amountLabel,
    required this.amountText,
    required this.amountController,
  });

  final String amountLabel;
  final String amountText;
  final TextEditingController amountController;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Matches Gold/Silver padding
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(16.r), // Matched to 16.r
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                amountLabel,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 20.h,
                  height: 18 / 20,
                  letterSpacing: 0,
                  color: const Color(0xFF9C9C9C), // Matched muted title color
                ),
              ),
              const Spacer(),
              Text(
                amountText,
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 28.h, // Matched to 28.h
                  height: 18 / 20,
                  letterSpacing: 0,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 58.h, // Matched fixed container height
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF312F30),
              borderRadius: BorderRadius.circular(8.r), // Matched to 8.r
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.000',
                      hintStyle: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: 24.h,
                        height: 18 / 24,
                        letterSpacing: 0,
                        color: const Color(0xFF9C9C9C),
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
                      color: const Color(0xFF9C9C9C), // Matched input color
                    ),
                  ),
                ),
                Text(
                  'KD', // Kept currency as KD
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 24.h,
                    height: 18 / 24,
                    letterSpacing: 0,
                    color: const Color(0xFF9C9C9C),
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
class _WalletActionButton extends StatelessWidget {
  const _WalletActionButton({
    required this.label,
    this.filled = false,
    this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return SizedBox(
      height: 48,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: filled ? Colors.transparent : null,
        highlightColor: filled ? Colors.transparent : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient:
                filled
                    ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF9E9A1), Color(0xFFF3DF8A)],
                    )
                    : null,
            color: filled ? null : const Color(0xFF2F2C31),
            border: Border.all(
              color: filled ? Colors.transparent : AyarTheme.gold,
              width: 1.4,
            ),
            boxShadow:
                filled
                    ? []
                    : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.35),
                        blurRadius: 16.r,
                        offset: const Offset(0, 10),
                      ),
                    ],
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AyarTheme.primaryFontFamily,
                fontWeight: FontWeight.w700,
                fontSize: 24.h,
                height: 18 / 24,
                letterSpacing: 0,
                color: filled ? AyarTheme.charcoal : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      context.tr(text),
      style: AyarTheme.title.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _FundTransactionCard extends StatelessWidget {
  const _FundTransactionCard({
    required this.amount,
    required this.description,
    required this.dateTime,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
  });

  factory _FundTransactionCard.fromTransaction(WalletTransactionDto tx) {
    // Parse date/time and combine them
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
                // Check if it's in seconds or milliseconds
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
          // If parsing failed, log for debugging and show the raw date string
          debugPrint('Failed to parse date: $dateString');
          dateTimeStr = dateString;
        }
      } catch (e) {
        // If all parsing fails, log and show the raw string
        debugPrint('Error parsing date ${tx.createdOn}: $e');
        dateTimeStr = tx.createdOn ?? 'N/A';
      }
    } else {
      debugPrint('Transaction ${tx.id} has no createdOn date');
    }

    // Format amount with sign based on transaction type
    // Type ID 1 = amount added (+), Type ID 2 = amount withdrawn (-)
    final transactionTypeId = tx.transactionTypeId ?? 0;
    final amountValue = tx.transactionAmount ?? 0.0;
    final sign =
        transactionTypeId == 1 ? '+' : (transactionTypeId == 2 ? '-' : '');
    final amount =
        sign.isNotEmpty
            ? '$sign ${amountValue.toStringAsFixed(3)} KD'
            : '${amountValue.toStringAsFixed(3)} KD';

    // Get description
    final description = tx.description ?? 'Transaction';

    // Determine status and color
    final status = tx.status ?? 'Pending';
    Color statusColor;
    IconData statusIcon;
    if (status.toLowerCase().contains('success') ||
        status.toLowerCase().contains('credited') ||
        status.toLowerCase().contains('completed')) {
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

    return _FundTransactionCard(
      amount: amount,
      description: description,
      dateTime: dateTimeStr,
      status: status,
      statusColor: statusColor,
      statusIcon: statusIcon,
    );
  }

  final String amount;
  final String description;
  final String dateTime;
  final String status;
  final Color statusColor;
  final IconData statusIcon;

  @override
  @override
  Widget build(BuildContext context) {
    // Synchronized Styles to match TradeTransactionCard
    final labelStyle = AyarTheme.hint.copyWith(
      color: const Color(0xFFC1C1C1), // Matched grey hex
      fontSize: 16.h,
      fontWeight: FontWeight.w400,
    );
    final valueStyle = AyarTheme.body.copyWith(
      fontSize: 20.h, // Matched size
      color: Colors.white,
      fontWeight: FontWeight.w400,
    );

    // Reference logic: Split dateTime string for the column layout
    // Assuming format: "DD/MM/YYYY HH:MM:SS AM/PM"
    List<String> dateTimeParts = dateTime.split(' ');
    String dateOnly = dateTimeParts.isNotEmpty ? dateTimeParts[0] : '';
    String timeOnly = dateTimeParts.length > 1 ? "${dateTimeParts[1]} ${dateTimeParts[2]}" : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF404040), // Matched background color
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          // Row 1: Amount, Description, (Empty/Spacer), and Icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _SimpleInfo(label: 'Amount', value: amount, lStyle: labelStyle, vStyle: valueStyle),
              ),
              // Fund transactions often have longer descriptions, so we give it more room
              Expanded(
                flex: 2,
                child: _SimpleInfo(label: 'Description', value: description, lStyle: labelStyle, vStyle: valueStyle),
              ),
              _StatusIndicator(color: statusColor, icon: statusIcon),
            ],
          ),
          SizedBox(height: 16.h),
          // Row 2: Time, Date, Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _SimpleInfo(label: 'Time', value: timeOnly, lStyle: labelStyle, vStyle: valueStyle),
              ),
              Expanded(
                child: _SimpleInfo(label: 'Date', value: dateOnly, lStyle: labelStyle, vStyle: valueStyle),
              ),
              Expanded(
                child: _SimpleInfo(label: 'Status', value: status, lStyle: labelStyle, vStyle: valueStyle),
              ),
              const SizedBox(width: 40), // Matches the width of the StatusIndicator above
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
