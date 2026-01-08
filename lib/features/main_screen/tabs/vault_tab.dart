import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/features/vault/view/screens/screens.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/price_trend_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VaultTab extends ConsumerStatefulWidget {
  const VaultTab({super.key});

  @override
  ConsumerState<VaultTab> createState() => _VaultTabState();
}

class _VaultTabState extends ConsumerState<VaultTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vaultControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultControllerProvider);
    final vault = vaultState.vault;
    final livePrices = vaultState.livePrices;
    final isLoading = vaultState.loading && !vaultState.hasLoaded;

    // Extract data from API responses
    final cashWallet = vault?.cashWallet;
    final goldWallet = vault?.goldWallet;
    final silverWallet = vault?.silverWallet;

    // Format balances
    final cashBalance = cashWallet?.balanceFormatted != null
        ? formatCurrencyForLanguage(context, cashWallet?.balanceFormatted)
        : '0.000 KWD';
    final cashMovement =
        cashWallet?.recentTransactionAmount != null
            ? '${cashWallet!.recentTransactionAmount! >= 0 ? '+' : ''}${cashWallet.recentTransactionAmount!.toStringAsFixed(3)}'
            : '+ 0.000';
    final cashTotalCredit =
        cashWallet?.totalCredit.toStringAsFixed(3) ?? '0.000';
    final cashTotalDebit = cashWallet?.totalDebit.toStringAsFixed(3) ?? '0.000';
    final cashTotalWithdraw =
        cashTotalDebit; // Assuming withdraw is part of debit

    // Gold wallet data
    final goldBalance = goldWallet?.balanceFormatted != null
        ? formatCurrencyForLanguage(context, goldWallet?.balanceFormatted)
        : '0.000 gm';
    final goldPerOunceRaw =
        goldWallet?.buyPriceFormatted ??
        livePrices?.gold.buyPrice ??
        '0.000 \$';
    final goldPerOunce = formatCurrencyForLanguage(context, goldPerOunceRaw);
    final goldBuyPriceRaw =
        goldWallet?.buyPriceFormatted ??
        livePrices?.gold.buyPrice ??
        '0.000 KD';
    final goldBuyPrice = formatCurrencyForLanguage(context, goldBuyPriceRaw);
    final goldSellPriceRaw =
        goldWallet?.sellPriceFormatted ??
        livePrices?.gold.sellPrice ??
        '0.000 KD';
    final goldSellPrice = formatCurrencyForLanguage(context, goldSellPriceRaw);
    final goldPriceIncreased =
        goldWallet?.hasPriceIncreased ?? livePrices?.gold.increased ?? false;

    // Silver wallet data
    final silverBalance = silverWallet?.balanceFormatted != null
        ? formatCurrencyForLanguage(context, silverWallet?.balanceFormatted)
        : '0.000 gm';
    final silverPerOunceRaw =
        silverWallet?.buyPriceFormatted ??
        livePrices?.silver.buyPrice ??
        '0.000 \$';
    final silverPerOunce = formatCurrencyForLanguage(context, silverPerOunceRaw);
    final silverBuyPriceRaw =
        silverWallet?.buyPriceFormatted ??
        livePrices?.silver.buyPrice ??
        '0.000 KD';
    final silverBuyPrice = formatCurrencyForLanguage(context, silverBuyPriceRaw);
    final silverSellPriceRaw =
        silverWallet?.sellPriceFormatted ??
        livePrices?.silver.sellPrice ??
        '0.000 KD';
    final silverSellPrice = formatCurrencyForLanguage(context, silverSellPriceRaw);
    final silverPriceIncreased =
        silverWallet?.hasPriceIncreased ??
        livePrices?.silver.increased ??
        false;

    return Column(
      children: [
        MainScreenAppBar(
          onRefresh:
              () =>
                  ref.read(vaultControllerProvider.notifier).load(force: true),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Show shimmer cards while loading initially
                        if (isLoading) ...[
                          AyarShimmer.box(
                            height: 160,
                            radius: BorderRadius.circular(24),
                          ),
                          const SizedBox(height: 12),
                          AyarShimmer.box(
                            height: 160,
                            radius: BorderRadius.circular(24),
                          ),
                          const SizedBox(height: 12),
                          AyarShimmer.box(
                            height: 160,
                            radius: BorderRadius.circular(24),
                          ),
                        ] else ...[
                          _FundCard(
                            balance: cashBalance,
                            movement: cashMovement,
                            totalCredit: cashTotalCredit,
                            totalDebit: cashTotalDebit,
                            totalWithdraw: cashTotalWithdraw,
                            onDetails:
                                () => _openVaultScreen(
                                  context,
                                  const FundWalletScreen(),
                                ),
                          ),
                          const SizedBox(height: 12),
                          _PreciousCard(
                            title: 'Gold Wallet',
                            asset: 'assets/images/cards/gold_wallet_card.png',
                            available: goldBalance,
                            perOunce: goldPerOunce,
                            buyPrice: goldBuyPrice,
                            sellPrice: goldSellPrice,
                            priceIncreased: goldPriceIncreased,
                            onDetails:
                                () => _openVaultScreen(
                                  context,
                                  const GoldWalletScreen(),
                                ),
                            actionLabel: 'Add Gold',
                            actionIconAsset:
                                'assets/icons/add_gold_card_icon.png',
                            textColor: Colors.black87,
                            labelColor: Colors.black54,
                            detailButtonBg: Colors.black.withOpacity(0.05),
                            detailButtonText: Colors.black87,
                            detailButtonIconColor: Colors.black87,
                          ),
                          const SizedBox(height: 12),
                          _PreciousCard(
                            title: 'Silver Wallet',
                            asset: 'assets/images/cards/silver_wallet_card.png',
                            available: silverBalance,
                            perOunce: silverPerOunce,
                            buyPrice: silverBuyPrice,
                            sellPrice: silverSellPrice,
                            priceIncreased: silverPriceIncreased,
                            onDetails:
                                () => _openVaultScreen(
                                  context,
                                  const SilverWalletScreen(),
                                ),
                            actionLabel: 'Add Silver',
                            actionIconAsset: 'assets/icons/add_silver_icon.png',
                            textColor: Colors.black87,
                            labelColor: Colors.black54,
                            detailButtonBg: Colors.black.withOpacity(0.05),
                            detailButtonText: Colors.white70,
                            detailButtonIconColor: Colors.white70,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openVaultScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _FundCard extends StatelessWidget {
  const _FundCard({
    required this.balance,
    required this.movement,
    required this.onDetails,
    this.totalCredit = '0.000',
    this.totalDebit = '0.000',
    this.totalWithdraw = '0.000',
  });

  final String balance;
  final String movement;
  final String totalCredit;
  final String totalDebit;
  final String totalWithdraw;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return _VaultCardBackground(
      asset: 'assets/images/cards/fund_wallet_card.png',
      overlayColor: Colors.black.withOpacity(0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Fund Wallet',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.title.copyWith(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    balance,
                    style: AyarTheme.title.copyWith(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Available',
                    style: AyarTheme.body.copyWith(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent Transaction',
                style: AyarTheme.body.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 2),
              Text(
                movement,
                style: AyarTheme.title.copyWith(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VaultActionCircle(
                label: 'Add Funds',
                iconAsset: 'assets/icons/fund_wallet_icon.png',
                iconColor: const Color(0xFF4ADE80), // Light green
                circleBackground: Colors.transparent,
                borderColor: const Color(0xFF4ADE80).withOpacity(0.3),
                size: 40,
                labelStyle: AyarTheme.hint.copyWith(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 16),
              _VaultStatCircle(
                label: 'Total Credit',
                value: totalCredit,
                size: 40,
                labelStyle: AyarTheme.hint.copyWith(fontSize: 11),
              ),
              const SizedBox(width: 8),
              _VaultStatCircle(
                label: 'Total Debit',
                value: totalDebit,
                size: 40,
                labelStyle: AyarTheme.hint.copyWith(fontSize: 11),
              ),
              const SizedBox(width: 8),
              _VaultStatCircle(
                label: 'Total Withdraw',
                value: totalWithdraw,
                size: 40,
                labelStyle: AyarTheme.hint.copyWith(fontSize: 11),
              ),
              const Spacer(),
              SizedBox(
                height: 40,
                child: _VaultDetailButton(
                  onPressed: onDetails,
                  compact: true,
                  backgroundColor: Colors.white.withOpacity(0.18),
                  textColor: Colors.white,
                  iconColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreciousCard extends StatelessWidget {
  const _PreciousCard({
    required this.title,
    required this.asset,
    required this.available,
    required this.perOunce,
    required this.onDetails,
    required this.actionLabel,
    this.actionIconAsset,
    this.textColor = Colors.white,
    this.labelColor,
    this.detailButtonBg,
    this.detailButtonText,
    this.detailButtonIconColor,
    this.buyPrice = '0.000',
    this.sellPrice = '0.000',
    this.priceIncreased = false,
  });

  final String title;
  final String asset;
  final String available;
  final String perOunce;
  final String buyPrice;
  final String sellPrice;
  final bool priceIncreased;
  final VoidCallback onDetails;
  final String actionLabel;
  final String? actionIconAsset;
  final Color textColor;
  final Color? labelColor;
  final Color? detailButtonBg;
  final Color? detailButtonText;
  final Color? detailButtonIconColor;

  @override
  Widget build(BuildContext context) {
    return _VaultCardBackground(
      asset: asset,
      overlayColor: Colors.black.withOpacity(0.15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.title.copyWith(
                    fontSize: 24,
                    color: textColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    available,
                    style: AyarTheme.title.copyWith(
                      fontSize: 24,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Available',
                    style: AyarTheme.body.copyWith(
                      color: (labelColor ?? Colors.white70),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Per Ounce',
                style: AyarTheme.body.copyWith(
                  color: labelColor ?? Colors.white70,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                perOunce,
                style: AyarTheme.title.copyWith(
                  fontSize: 21,
                  color: textColor,
                  height: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VaultActionCircle(
                label: actionLabel,
                iconAsset: actionIconAsset,
                // iconColor omitted to preserve original icon colors (no tinting)
                circleBackground: Colors.white.withOpacity(0.9),
                size: 40,
                onTap: onDetails, // Make icon clickable to open wallet screen
                labelStyle: AyarTheme.hint.copyWith(
                  color: labelColor ?? Colors.white70,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 24),
              _VaultStatCircle(
                label: 'Buy Price',
                value: buyPrice.split(' ').first, // Extract number part
                size: 40,
                textColor: textColor,
                labelColor: labelColor,
                priceIncreased: priceIncreased,
                labelStyle: AyarTheme.hint.copyWith(
                  fontSize: 11,
                  color: labelColor ?? Colors.white70,
                ),
              ),
              const SizedBox(width: 16),
              _VaultStatCircle(
                label: 'Sell Price',
                value: sellPrice.split(' ').first, // Extract number part
                size: 40,
                textColor: textColor,
                labelColor: labelColor,
                priceIncreased: priceIncreased,
                labelStyle: AyarTheme.hint.copyWith(
                  fontSize: 11,
                  color: labelColor ?? Colors.white70,
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 40,
                child: _VaultDetailButton(
                  onPressed: onDetails,
                  compact: true,
                  backgroundColor:
                      detailButtonBg ?? Colors.white.withOpacity(0.2),
                  textColor: detailButtonText ?? Colors.black.withOpacity(0.75),
                  iconColor:
                      detailButtonIconColor ?? Colors.black.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VaultCardBackground extends StatelessWidget {
  const _VaultCardBackground({
    required this.asset,
    required this.child,
    this.overlayColor,
    this.height,
  });

  final String asset;
  final Widget child;
  final Color? overlayColor;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(24);
    final overlayBase = overlayColor ?? Colors.black.withOpacity(0.55);
    final startOpacity =
        (overlayBase.opacity * 1.25).clamp(0.0, 1.0).toDouble();
    final endOpacity = (overlayBase.opacity * 0.6).clamp(0.0, 1.0).toDouble();
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                overlayBase.withOpacity(startOpacity),
                overlayBase.withOpacity(endOpacity),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          padding: const EdgeInsets.all(10),
          child: child,
        ),
      ),
    );
    if (height != null) {
      return SizedBox(height: height, child: card);
    }
    return card;
  }
}

class _VaultActionCircle extends StatelessWidget {
  const _VaultActionCircle({
    required this.label,
    this.icon,
    this.iconAsset,
    this.iconColor,
    this.circleBackground,
    this.borderColor,
    this.size = 52,
    this.labelStyle,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final String? iconAsset;
  final Color? iconColor;
  final Color? circleBackground;
  final Color? borderColor;
  final double size;
  final TextStyle? labelStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: circleBackground ?? Colors.white.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Center(
        child:
            iconAsset != null
                ? (iconColor != null
                    ? Image.asset(
                        iconAsset!,
                        width: 20,
                        height: 20,
                        color: iconColor,
                      )
                    : Image.asset(
                        iconAsset!,
                        width: 20,
                        height: 20,
                        // No color parameter to preserve original icon colors
                      ))
                : Icon(icon ?? Icons.payment, color: iconColor ?? AyarTheme.gold, size: 18),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        onTap != null
            ? GestureDetector(
                onTap: onTap,
                child: circle,
              )
            : circle,
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              labelStyle ??
              AyarTheme.hint.copyWith(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _VaultStatCircle extends StatelessWidget {
  const _VaultStatCircle({
    required this.label,
    required this.value,
    this.size = 52,
    this.textColor,
    this.labelColor,
    this.priceIncreased,
    this.labelStyle,
  });

  final String label;
  final String value;
  final double size;
  final Color? textColor;
  final Color? labelColor;
  final bool? priceIncreased;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    // Parse value to split integer and decimal parts
    // Format: "43.500" or "1,651.800"
    String integerPart = '';
    String decimalPart = '';

    if (value.contains('.')) {
      final parts = value.split('.');
      integerPart = parts[0];
      decimalPart = '.${parts.length > 1 ? parts[1] : '000'}';
    } else {
      integerPart = value;
      decimalPart = '.000';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  integerPart,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.title.copyWith(
                    color: textColor ?? Colors.white,
                    fontSize: 13,
                    height: 1.0,
                  ),
                ),
                Text(
                  decimalPart,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.title.copyWith(
                    color: textColor ?? Colors.white,
                    fontSize: 13,
                    height: 1.0,
                  ),
                ),
                if (priceIncreased != null) ...[
                  const SizedBox(height: 2),
                  PriceTrendIcon(up: priceIncreased!, size: 10),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              labelStyle ??
              AyarTheme.hint.copyWith(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _VaultDetailButton extends StatelessWidget {
  const _VaultDetailButton({
    required this.onPressed,
    this.compact = false,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
  });

  final VoidCallback onPressed;
  final bool compact;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final button = TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: backgroundColor ?? Colors.white.withOpacity(0.2),
        foregroundColor: textColor ?? Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 18,
          vertical: compact ? 8 : 10,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'View Details',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: AyarTheme.body.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: textColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
    if (compact) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 118),
        child: button,
      );
    }
    return button;
  }
}
