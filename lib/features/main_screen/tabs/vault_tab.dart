import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/features/vault/view/screens/screens.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/price_trend_icon.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Shared label style for all vault card bottom row labels (Add Funds, Total Credit, Total Debit, Total Withdraw, Add Gold, Add Silver, Buy Price, Sell Price)
TextStyle _getVaultLabelStyle(Color color, {double? fontSize}) {
  final finalFontSize = fontSize ?? 28.0; // Default to 28.0 if not specified
  return TextStyle(
    fontFamily: AyarTheme.primaryFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: finalFontSize,
    height: 18 / finalFontSize, // Maintains line-height ratio (18px / fontSize)
    letterSpacing: 0.0,
    color: color,
  );
}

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
      final session = ref.read(appSessionControllerProvider).valueOrNull;
      if (session?.loggedIn == true) {
        ref.read(vaultControllerProvider.notifier).load();
      }
    });
  }

  Future<void> _openLoginSheet() async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (!mounted || result == null) return;
    ref.read(vaultControllerProvider.notifier).load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Log screen dimensions and ScreenUtil values
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final devicePixelRatio = mediaQuery.devicePixelRatio;
    final textScaleFactor = mediaQuery.textScaleFactor;

    if (kDebugMode) {
      final scaleWidth = screenWidth / 440.0;
      final scaleHeight = screenHeight / 956.0;
      final avgScale = (scaleWidth + scaleHeight) / 2.0;
      print('═══════════════════════════════════════════════════════════');
      print('[VaultTab] SCREEN DIMENSIONS:');
      print('  Screen Width: $screenWidth');
      print('  Screen Height: $screenHeight');
      print('  Device Pixel Ratio: $devicePixelRatio');
      print('  Text Scale Factor: $textScaleFactor');
      print('  Scale Width: $scaleWidth');
      print('  Scale Height: $scaleHeight');
      print('  Average Scale: $avgScale');
      print('  Is Large Screen: ${screenWidth > 440 || screenHeight > 956}');
      print('═══════════════════════════════════════════════════════════');
    }

    final session = ref.watch(appSessionControllerProvider).valueOrNull;
    final isLoggedIn = session?.loggedIn ?? false;
    final vaultState = ref.watch(vaultControllerProvider);
    final vault = vaultState.vault;
    final livePrices = vaultState.livePrices;
    final isLoading = vaultState.loading && !vaultState.hasLoaded;

    // Show API error message when vault load fails (only when errorMessage is set)
    ref.listen<VaultState>(vaultControllerProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          next.hasLoaded &&
          previous?.errorMessage != message) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    });

    // Extract data from API responses
    final cashWallet = vault?.cashWallet;
    final goldWallet = vault?.goldWallet;
    final silverWallet = vault?.silverWallet;

    // Format balances
    final cashBalance =
        cashWallet?.balanceFormatted != null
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
    final goldBalance =
        goldWallet?.balanceFormatted != null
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
    final silverBalance =
        silverWallet?.balanceFormatted != null
            ? formatCurrencyForLanguage(context, silverWallet?.balanceFormatted)
            : '0.000 gm';
    final silverPerOunceRaw =
        silverWallet?.buyPriceFormatted ??
        livePrices?.silver.buyPrice ??
        '0.000 \$';
    final silverPerOunce = formatCurrencyForLanguage(
      context,
      silverPerOunceRaw,
    );
    final silverBuyPriceRaw =
        silverWallet?.buyPriceFormatted ??
        livePrices?.silver.buyPrice ??
        '0.000 KD';
    final silverBuyPrice = formatCurrencyForLanguage(
      context,
      silverBuyPriceRaw,
    );
    final silverSellPriceRaw =
        silverWallet?.sellPriceFormatted ??
        livePrices?.silver.sellPrice ??
        '0.000 KD';
    final silverSellPrice = formatCurrencyForLanguage(
      context,
      silverSellPriceRaw,
    );
    final silverPriceIncreased =
        silverWallet?.hasPriceIncreased ??
        livePrices?.silver.increased ??
        false;

    if (!isLoggedIn) {
      return Column(
        children: [
          const MainScreenAppBar(),
          Expanded(child: _VaultLoginPrompt(onLogin: _openLoginSheet)),
        ],
      );
    }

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
              // Calculate available height for content
              // Subtract padding and spacing: top padding + 2 gaps between 3 cards + bottom padding
              final cardSpacing = 12.0;
              final totalSpacing = cardSpacing * 2; // 2 gaps between 3 cards
              final verticalPadding = 16.0; // Top and bottom padding combined
              final availableHeight =
                  constraints.maxHeight - totalSpacing - verticalPadding;

              // Calculate height for each card (distribute evenly)
              // Use a minimum height but allow cards to grow proportionally
              final minCardHeight = 140.0;
              final cardHeight = (availableHeight / 3).clamp(
                minCardHeight,
                double.infinity,
              );

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    // Show shimmer cards while loading initially
                    if (isLoading) ...[
                      Expanded(
                        child: AyarShimmer.box(
                          height: cardHeight,
                          radius: BorderRadius.circular(24),
                        ),
                      ),
                      SizedBox(height: cardSpacing),
                      Expanded(
                        child: AyarShimmer.box(
                          height: cardHeight,
                          radius: BorderRadius.circular(24),
                        ),
                      ),
                      SizedBox(height: cardSpacing),
                      Expanded(
                        child: AyarShimmer.box(
                          height: cardHeight,
                          radius: BorderRadius.circular(24),
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: _FundCard(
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
                          cardHeight: cardHeight,
                        ),
                      ),
                      SizedBox(height: cardSpacing),
                      Expanded(
                        child: _PreciousCard(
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
                          cardHeight: cardHeight,
                        ),
                      ),
                      SizedBox(height: cardSpacing),
                      Expanded(
                        child: _PreciousCard(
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
                          cardHeight: cardHeight,
                        ),
                      ),
                    ],
                  ],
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

class _VaultLoginPrompt extends StatelessWidget {
  const _VaultLoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: AyarTheme.gold.withOpacity(0.8)),
            const SizedBox(height: 12),
            Text(
              'Please sign in to access your Vault',
              style: AyarTheme.title.copyWith(fontSize: 24),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your gold, silver, and cash wallets after signing in.',
              style: AyarTheme.body.copyWith(fontSize: 21),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AyarButton(label: 'Sign in', expanded: false, onPressed: onLogin),
          ],
        ),
      ),
    );
  }
}

class _FundCard extends StatelessWidget {
  const _FundCard({
    required this.balance,
    required this.movement,
    required this.onDetails,
    required this.cardHeight,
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
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    return _VaultCardBackground(
      asset: 'assets/images/cards/fund_wallet_card.png',
      overlayColor: Colors.black.withOpacity(0.45),
      height: cardHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate flexible spacing based on available height
          final availableHeight = constraints.maxHeight;
          final isCompact = availableHeight < 160;
          final isVeryCompact = availableHeight < 145;
          final isExtremelyCompact = availableHeight < 135;
          final isUltraCompact =
              availableHeight < 125; // New breakpoint for very small screens
          final verticalSpacing =
              isUltraCompact
                  ? 0.0
                  : (isExtremelyCompact
                      ? 0.0
                      : (isVeryCompact ? 1.0 : (isCompact ? 3.0 : 6.0)));
          final bottomSpacing =
              isUltraCompact
                  ? 0.0
                  : (isExtremelyCompact
                      ? 0.0
                      : (isVeryCompact ? 1.0 : (isCompact ? 3.0 : 10.0)));

          // Debug: Log card dimensions and font sizes
          final mediaQuery = MediaQuery.of(context);
          final screenWidth = mediaQuery.size.width;
          final isLargeScreen = screenWidth > 400;
          final largeScreenMultiplier =
              isLargeScreen ? 1.3 : 1.0; // 30% larger on large screens

          if (kDebugMode) {
            final baseTitleFontSize =
                isExtremelyCompact
                    ? 22.0
                    : (isVeryCompact ? 24.0 : (isCompact ? 26.0 : 30.0));
            final titleFontSize = baseTitleFontSize * largeScreenMultiplier;
            final baseAvailableFontSize = isUltraCompact ? 14.0 : 16.0;
            final availableFontSize =
                baseAvailableFontSize * largeScreenMultiplier;
            final baseRecentTxFontSize =
                isUltraCompact
                    ? 16.0
                    : (isVeryCompact ? 17.0 : (isCompact ? 18.0 : 20.0));
            final recentTxFontSize =
                baseRecentTxFontSize * largeScreenMultiplier;
            final baseMovementFontSize =
                isUltraCompact
                    ? 18.0
                    : (isVeryCompact ? 19.0 : (isCompact ? 21.0 : 23.0));
            final movementFontSize =
                baseMovementFontSize * largeScreenMultiplier;

            print('[FundCard] CARD DIMENSIONS:');
            print(
              '  Screen Width: $screenWidth, Is Large Screen: $isLargeScreen',
            );
            print('  Large Screen Multiplier: $largeScreenMultiplier');
            print('  Card Height: $cardHeight');
            print('  Available Height: $availableHeight');
            print(
              '  Is Compact: $isCompact, Very Compact: $isVeryCompact, Extremely Compact: $isExtremelyCompact',
            );
            print(
              '  Base Title Font Size: $baseTitleFontSize → Final: $titleFontSize',
            );
            print(
              '  Base Available Font Size: $baseAvailableFontSize → Final: $availableFontSize',
            );
            print(
              '  Base Recent Transaction Font Size: $baseRecentTxFontSize → Final: $recentTxFontSize',
            );
            print(
              '  Base Movement Font Size: $baseMovementFontSize → Final: $movementFontSize',
            );
            print(
              '  Vertical Spacing: $verticalSpacing, Bottom Spacing: $bottomSpacing',
            );
          }

          return SizedBox(
            height: constraints.maxHeight,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.max,
                children: [
                  // Top Row: Title and Balance
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Text(
                          'Fund Wallet',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            fontSize: 24.h,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                            height: 0.75, // 18px / 24px = 0.75
                            letterSpacing: 0.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              balance,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 28.h,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 0.642857, // 18px / 28px = 0.642857
                                letterSpacing: 0.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Available',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize: 16.h,
                              fontWeight: FontWeight.w400,
                              color: Colors.white70,
                              height: 1.125, // 18px / 16px = 1.125
                              letterSpacing: 0.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Middle Section: Recent Transaction
                  Flexible(
                    fit: FlexFit.loose,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Recent Transaction',
                            style: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize: 20.h,
                              fontWeight: FontWeight.w400,
                              color: Colors.white70,
                              height: 0.9, // 18px / 20px = 0.9
                              letterSpacing: 0.0,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            movement,
                            style: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize: 20.h,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 0.9, // 18px / 20px = 0.9
                              letterSpacing: 0.0,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Bottom Row: Stat Circles and View Details Button
                  Flexible(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Stat Circles Row - Aligned to left with same margin as other text
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Expanded(
                                child: _VaultActionCircle(
                                  label: 'Add Funds',
                                  iconAsset:
                                      'assets/icons/fund_wallet_icon.png',
                                  iconColor: const Color(
                                    0xFF4ADE80,
                                  ), // Light green
                                  circleBackground: Colors.transparent,
                                  borderColor: const Color(
                                    0xFF4ADE80,
                                  ).withOpacity(0.3),
                                  size:
                                      88.0, // Further increased size to fill space
                                  iconSize:
                                      56.0, // Increased icon size for Add Funds button
                                  labelStyle: _getVaultLabelStyle(
                                    Colors.white70,
                                    fontSize: 28.h,
                                  ), // Increased font size for better visibility
                                  onTap: onDetails,
                                ),
                              ),
                              SizedBox(width: 4.0), // Reduced spacing
                              Expanded(
                                child: _VaultStatCircle(
                                  label: 'Total Credit',
                                  value: totalCredit,
                                  size:
                                      88.0, // Further increased size to fill space
                                  labelStyle: _getVaultLabelStyle(
                                    Colors.white70,
                                    fontSize: 28.h,
                                  ), // Increased font size for better visibility
                                ),
                              ),
                              SizedBox(width: 4.0), // Reduced spacing
                              Expanded(
                                child: _VaultStatCircle(
                                  label: 'Total Debit',
                                  value: totalDebit,
                                  size:
                                      88.0, // Further increased size to fill space
                                  labelStyle: _getVaultLabelStyle(
                                    Colors.white70,
                                    fontSize: 28.h,
                                  ), // Increased font size for better visibility
                                ),
                              ),
                              SizedBox(width: 4.0), // Reduced spacing
                              Expanded(
                                child: _VaultStatCircle(
                                  label: 'Total Withdraw',
                                  value: totalWithdraw,
                                  size:
                                      88.0, // Further increased size to fill space
                                  labelStyle: _getVaultLabelStyle(
                                    Colors.white70,
                                    fontSize: 28.h,
                                  ), // Increased font size for better visibility
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          width: 4.0,
                        ), // Reduced spacing before button
                        // View Details Button - Same style as Gold/Silver cards but with white text and Figma font size (15px)
                        SizedBox(
                          height: 40.0,
                          child: _VaultDetailButton(
                            onPressed: onDetails,
                            compact: true,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            textColor:
                                Colors.white, // White text for Fund Wallet card
                            iconColor:
                                Colors.white, // White icon for Fund Wallet card
                            customTextStyle: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize:
                                  15.h, // Figma: 15px (keeping current size)
                              fontWeight: FontWeight.w700,
                              height: 1.2, // 18px / 15px = 1.2
                              letterSpacing: 0.0,
                              color:
                                  Colors
                                      .white, // Ensure white color in text style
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
        },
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
    required this.cardHeight,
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
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isLargeScreen = screenWidth > 400;
    final largeScreenMultiplier =
        isLargeScreen ? 1.3 : 1.0; // 30% larger on large screens

    return _VaultCardBackground(
      asset: asset,
      overlayColor: Colors.black.withOpacity(0.15),
      height: cardHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate flexible spacing based on available height
          final availableHeight = constraints.maxHeight;
          final isCompact = availableHeight < 160;
          final isVeryCompact = availableHeight < 145;
          final isExtremelyCompact = availableHeight < 135;
          final isUltraCompact =
              availableHeight < 125; // New breakpoint for very small screens
          final verticalSpacing =
              isUltraCompact
                  ? 0.0
                  : (isExtremelyCompact
                      ? 0.0
                      : (isVeryCompact ? 1.0 : (isCompact ? 3.0 : 6.0)));
          final bottomSpacing =
              isUltraCompact
                  ? 0.0
                  : (isExtremelyCompact
                      ? 0.0
                      : (isVeryCompact ? 1.0 : (isCompact ? 3.0 : 10.0)));

          // Debug: Log precious card dimensions and font sizes
          if (kDebugMode) {
            final baseTitleFontSize =
                isExtremelyCompact
                    ? 22.0
                    : (isVeryCompact ? 24.0 : (isCompact ? 26.0 : 30.0));
            final titleFontSize = baseTitleFontSize * largeScreenMultiplier;
            final baseAvailableFontSize = isUltraCompact ? 14.0 : 16.0;
            final availableFontSize =
                baseAvailableFontSize * largeScreenMultiplier;
            final basePerOunceLabelFontSize =
                isUltraCompact
                    ? 16.0
                    : (isVeryCompact ? 17.0 : (isCompact ? 18.0 : 20.0));
            final perOunceLabelFontSize =
                basePerOunceLabelFontSize * largeScreenMultiplier;
            final basePerOunceValueFontSize =
                isUltraCompact
                    ? 20.0
                    : (isVeryCompact ? 22.0 : (isCompact ? 24.0 : 26.0));
            final perOunceValueFontSize =
                basePerOunceValueFontSize * largeScreenMultiplier;

            print('[PreciousCard] CARD DIMENSIONS:');
            print(
              '  Screen Width: $screenWidth, Is Large Screen: $isLargeScreen',
            );
            print('  Large Screen Multiplier: $largeScreenMultiplier');
            print('  Card Height: $cardHeight');
            print('  Available Height: $availableHeight');
            print('  Title: $title');
            print(
              '  Base Title Font Size: $baseTitleFontSize → Final: $titleFontSize',
            );
            print(
              '  Base Available Font Size: $baseAvailableFontSize → Final: $availableFontSize',
            );
            print(
              '  Base Per Ounce Label Font Size: $basePerOunceLabelFontSize → Final: $perOunceLabelFontSize',
            );
            print(
              '  Base Per Ounce Value Font Size: $basePerOunceValueFontSize → Final: $perOunceValueFontSize',
            );
          }

          return SizedBox(
            height: constraints.maxHeight,
            child: Padding(
              padding: EdgeInsets.all(
                isExtremelyCompact ? 6 : (isVeryCompact ? 8 : 10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            fontSize: 24.h, // Match Fund Wallet: 24px
                            fontWeight: FontWeight.w400,
                            color: textColor,
                            height: 0.75, // 18px / 24px = 0.75
                            letterSpacing: 0.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              available,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 28.h, // Match Fund Wallet: 28px
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                height: 0.642857, // 18px / 28px = 0.642857
                                letterSpacing: 0.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (!isExtremelyCompact)
                            Text(
                              'Available',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize: 16.h, // Match Fund Wallet: 16px
                                fontWeight: FontWeight.w400,
                                color: (labelColor ?? Colors.white70),
                                height: 1.125, // 18px / 16px = 1.125
                                letterSpacing: 0.0,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  if (!isExtremelyCompact) ...[
                    if (verticalSpacing > 0) SizedBox(height: verticalSpacing),
                    Flexible(
                      fit: FlexFit.loose,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Per Ounce',
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize:
                                    20.h, // Match Fund Wallet "Recent Transaction": 20px
                                fontWeight: FontWeight.w400,
                                color: labelColor ?? Colors.white70,
                                height: 0.9, // 18px / 20px = 0.9
                                letterSpacing: 0.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              perOunce,
                              style: TextStyle(
                                fontFamily: AyarTheme.primaryFontFamily,
                                fontSize:
                                    20.h, // Match Fund Wallet transaction value: 20px
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                height: 0.9, // 18px / 20px = 0.9
                                letterSpacing: 0.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (bottomSpacing > 0) SizedBox(height: bottomSpacing),
                  ] else ...[
                    const Spacer(),
                  ],
                  SizedBox(
                    height:
                        isExtremelyCompact ? 6.0 : (isVeryCompact ? 8.0 : 12.0),
                  ),
                  Flexible(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stat Circles Row - Match Fund Wallet sizes
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _VaultActionCircle(
                              label: actionLabel,
                              iconAsset: actionIconAsset,
                              // iconColor omitted to preserve original icon colors (no tinting)
                              circleBackground: Colors.white.withOpacity(0.9),
                              size:
                                  72.0, // Consistent size: 72.0 for all circles
                              onTap:
                                  onDetails, // Make icon clickable to open wallet screen
                              labelStyle: _getVaultLabelStyle(
                                labelColor ?? Colors.white70,
                                fontSize: 28.0, // Match Total Credit font size
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ), // Increased spacing: 16.0 between all circles
                            _VaultStatCircle(
                              label: 'Buy Price',
                              value:
                                  buyPrice
                                      .split(' ')
                                      .first, // Extract number part
                              size:
                                  72.0, // Consistent size: 72.0 for all circles
                              textColor: textColor,
                              labelColor: labelColor,
                              priceIncreased: priceIncreased,
                              labelStyle: _getVaultLabelStyle(
                                labelColor ?? Colors.white70,
                                fontSize: 28.h, // Match Total Credit font size
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ), // Increased spacing: 16.0 between all circles
                            _VaultStatCircle(
                              label: 'Sell Price',
                              value:
                                  sellPrice
                                      .split(' ')
                                      .first, // Extract number part
                              size:
                                  72.0, // Consistent size: 72.0 for all circles
                              textColor: textColor,
                              labelColor: labelColor,
                              priceIncreased: priceIncreased,
                              labelStyle: _getVaultLabelStyle(
                                labelColor ?? Colors.white70,
                                fontSize: 28.h, // Match Total Credit font size
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // View Details Button - Match Fund Wallet font size (15px)
                        SizedBox(
                          height: 40.0,
                          child: _VaultDetailButton(
                            onPressed: onDetails,
                            compact: true,
                            backgroundColor:
                                detailButtonBg ?? Colors.white.withOpacity(0.2),
                            textColor:
                                detailButtonText ??
                                Colors.black.withOpacity(0.75),
                            iconColor:
                                detailButtonIconColor ??
                                Colors.black.withOpacity(0.6),
                            customTextStyle: TextStyle(
                              fontFamily: AyarTheme.primaryFontFamily,
                              fontSize: 15.h, // Match Fund Wallet: 15px
                              fontWeight: FontWeight.w700,
                              height: 1.2, // 18px / 15px = 1.2
                              letterSpacing: 0.0,
                              color:
                                  detailButtonText ??
                                  Colors.black.withOpacity(0.75),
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
        },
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
      // Use ConstrainedBox with minHeight to allow expansion while ensuring minimum size
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: height!),
        child: card,
      );
    }
    return card;
  }
}

class _VaultActionCircle extends StatelessWidget {
  const _VaultActionCircle({
    required this.label,
    this.icon, // Fallback icon when iconAsset is not provided
    this.iconAsset,
    this.iconColor,
    this.circleBackground,
    this.borderColor,
    this.size = 52,
    this.labelStyle,
    this.onTap,
    this.iconSize,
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
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFFD9D9D9),             // #D9D9D9 (100% opacity)
            const Color(0xFFC9C9C9).withOpacity(0.50), // #C9C9C9 at 50%
            const Color(0xFFE7E7E7).withOpacity(0.40), // #E7E7E7 at 40%
            const Color(0xFFFFE8E8).withOpacity(0.60), // #FFE8E8 at 60%
          ],
          // Optional: Adjust stops if Figma indicates specific positions
          stops: const [0.0, 0.33, 0.66, 1.0],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      padding: EdgeInsets.all(size <= 48.0 ? 4.0 : (size <= 52.0 ? 5.0 : 6.0)),
      child: Builder(
        builder: (context) {
          // Use custom iconSize if provided, otherwise default to 48.0
          final actualIconSize = iconSize ?? 48.0; // Icon size - default 48.0
          final paddingValue = size <= 48.0 ? 4.0 : (size <= 52.0 ? 5.0 : 6.0);

          if (kDebugMode) {
            print('[VaultActionCircle] ACTION CIRCLE:');
            print('  Label: $label');
            print('  Circle Size: $size');
            print('  Padding: $paddingValue');
            print('  Icon Size: $actualIconSize');
            print('  Label Font Size: ${labelStyle?.fontSize ?? "default"}');
          }

          return Center(
            child:
                iconAsset != null
                    ? (iconColor != null
                        ? Image.asset(
                          iconAsset!,
                          width: actualIconSize,
                          height: actualIconSize,
                          color: iconColor,
                        )
                        : Image.asset(
                          iconAsset!,
                          width: actualIconSize,
                          height: actualIconSize,
                          // No color parameter to preserve original icon colors
                        ))
                    : Icon(
                      icon ?? Icons.payment,
                      color: iconColor ?? AyarTheme.gold,
                      size: actualIconSize - 2.0, // Icon size
                    ),
          );
        },
      ),
    );

    // Calculate spacing between circle and label - increased for better visibility
    final isVeryCompactCircle = size <= 52.0;
    final isCompactCircle = size <= 56.0;
    // Increased vertical spacing between circle and label for better readability
    final spacing =
        isVeryCompactCircle
            ? 8.0 // Increased from 4.0 to 8.0
            : (isCompactCircle
                ? 10.0
                : 12.0); // Increased from 6.0/8.0 to 10.0/12.0

    // Allow containers to expand to use available space from Expanded widget.
    // The FittedBox ensures uniform scaling, and since all containers get equal
    // space from Expanded, they will scale uniformly.
    // Circle is centered above the text label
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circle with fixed size - centered above text
          SizedBox(
            width: size,
            height: size,
            child:
                onTap != null
                    ? GestureDetector(onTap: onTap, child: circle)
                    : circle,
          ),
          if (spacing > 0) SizedBox(height: spacing),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                labelStyle ??
                AyarTheme.hint.copyWith(
                  color: Colors.white70,
                  fontSize:
                      isVeryCompactCircle
                          ? 30.h
                          : (isCompactCircle ? 32.h : 34.h),
                  height:
                      isVeryCompactCircle
                          ? 0.85
                          : (isCompactCircle ? 0.9 : 0.85),
                ),
          ),
        ],
      ),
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

    // Calculate compact spacing based on circle size
    // Updated thresholds to accommodate larger circles
    final isVeryCompactCircle = size <= 52.h;
    final isCompactCircle = size <= 56.h;
    final isLargeCircle = size > 68.h;
    // Spacing between circle and label - increased for better visibility
    final spacing = isVeryCompactCircle ? 8.0 : (isCompactCircle ? 10.0 : 12.0);

    // Detect long numbers (4+ digits) to adjust font size dynamically
    final integerLength = integerPart.replaceAll(',', '').length;
    final isLongNumber = integerLength >= 4;
    final isVeryLongNumber = integerLength >= 5;

    // Calculate font sizes - dynamically adjust for longer numbers
    // Base font size based on circle size - ensure readability (at least 24px for values)
    double baseValueFontSize =
        isVeryCompactCircle
            ? 40.h
            : (isCompactCircle ? 44.h : (isLargeCircle ? 52.h : 48.h));

    // Reduce font size for longer numbers to prevent overflow
    final valueFontSize =
        isVeryLongNumber
            ? baseValueFontSize *
                0.65 // Reduce by 35% for very long numbers (5+ digits)
            : (isLongNumber
                ? baseValueFontSize *
                    0.75 // Reduce by 25% for long numbers (4 digits)
                : baseValueFontSize);

    final labelFontSize =
        labelStyle?.fontSize ??
        (isVeryCompactCircle
            ? 30.0
            : (isCompactCircle ? 32.0 : (isLargeCircle ? 34.0 : 34.0)));

    // Calculate padding - ensure minimum padding for long numbers
    // For long numbers, maintain sufficient padding to prevent overlap
    final basePadding =
        isVeryCompactCircle
            ? 2.0
            : (isCompactCircle ? 3.0 : (isLargeCircle ? 10.0 : 4.0));

    // Increase padding for longer numbers to prevent text from touching borders
    final padding =
        isVeryLongNumber
            ? basePadding +
                4.0 // Extra padding for very long numbers
            : (isLongNumber
                ? basePadding +
                    2.0 // Extra padding for long numbers
                : basePadding);

    // Debug: Log stat circle details
    if (kDebugMode) {
      print('[VaultStatCircle] CIRCLE DETAILS:');
      print('  Label: $label');
      print('  Value: $value (Integer: $integerPart, Decimal: $decimalPart)');
      print(
        '  Integer Length: $integerLength (Long: $isLongNumber, Very Long: $isVeryLongNumber)',
      );
      print('  Circle Size: $size');
      print(
        '  Is Very Compact: $isVeryCompactCircle, Is Compact: $isCompactCircle, Is Large: $isLargeCircle',
      );
      print('  Base Value Font Size: $baseValueFontSize');
      print('  Final Value Font Size: $valueFontSize');
      print('  Label Font Size: $labelFontSize');
      print('  Base Padding: $basePadding, Final Padding: $padding');
      print('  Spacing: $spacing');
    }

    final circleWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFFD9D9D9),             // #D9D9D9 (100% opacity)
            const Color(0xFFC9C9C9).withOpacity(0.50), // #C9C9C9 at 50%
            const Color(0xFFE7E7E7).withOpacity(0.40), // #E7E7E7 at 40%
            const Color(0xFFFFE8E8).withOpacity(0.60), // #FFE8E8 at 60%
          ],
          // Optional: Adjust stops if Figma indicates specific positions
          stops: const [0.0, 0.33, 0.66, 1.0],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      padding: EdgeInsets.all(padding),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (context) {
                final actualValueFontSize = valueFontSize;
                if (kDebugMode) {
                  print('[VaultStatCircle] RENDERING VALUES:');
                  print('  Integer Part: "$integerPart"');
                  print('  Decimal Part: "$decimalPart"');
                  print('  Actual Value Font Size: $actualValueFontSize');
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      integerPart,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AyarTheme.title.copyWith(
                        color: textColor ?? Colors.white,
                        fontSize: actualValueFontSize,
                        height: 0.85,
                        fontWeight: FontWeight.w700, // Bold for integer part
                      ),
                    ),
                    Text(
                      decimalPart,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AyarTheme.title.copyWith(
                        color: textColor ?? Colors.white,
                        fontSize: actualValueFontSize,
                        height: 0.85,
                        fontWeight:
                            FontWeight.w400, // Regular/normal for decimal part
                      ),
                    ),
                  ],
                );
              },
            ),
            if (priceIncreased != null) ...[
              SizedBox(height: isVeryCompactCircle ? 0 : 2.0),
              if (!isVeryCompactCircle)
                PriceTrendIcon(
                  up: priceIncreased!,
                  size: 16.0,
                ), // Increased from 7-8 to 16.0 for better visibility
            ],
          ],
        ),
      ),
    );

    // Allow containers to expand to use available space from Expanded widget.
    // The FittedBox ensures uniform scaling, and since all containers get equal
    // space from Expanded, they will scale uniformly.
    // Circle is centered above the text label
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circle with fixed size - centered above text
          SizedBox(width: size, height: size, child: circleWidget),
          if (spacing > 0) SizedBox(height: spacing),
          Builder(
            builder: (context) {
              final actualLabelFontSize = labelStyle?.fontSize ?? 12.0;
              if (kDebugMode) {
                print('[VaultStatCircle] RENDERING LABEL:');
                print('  Label: "$label"');
                print('  Actual Label Font Size: $actualLabelFontSize');
                print('  Using Custom Style: ${labelStyle != null}');
                print(
                  '  Padding: ${isVeryCompactCircle ? 2.0 : (isCompactCircle ? 3.0 : 4.0)}',
                );
              }
              // Figma specs: 12px font, 400 weight, 18px line-height, center aligned
              return Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style:
                    labelStyle ??
                    TextStyle(
                      fontFamily: AyarTheme.primaryFontFamily,
                      fontSize: 12.h, // Figma: 12px
                      fontWeight: FontWeight.w400, // Figma: Regular
                      height: 1.5, // 18px / 12px = 1.5 (Figma line-height)
                      letterSpacing: 0.0, // Figma: 0px
                      color: Colors.white70,
                    ),
              );
            },
          ),
        ],
      ),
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
    this.customTextStyle,
  });

  final VoidCallback onPressed;
  final bool compact;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final TextStyle? customTextStyle;

  @override
  Widget build(BuildContext context) {
    final button = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        // FIX: Only apply 'color' if 'gradient' is null, and vice versa.
        // color: backgroundColor,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFD9D9D9),
            const Color(0xFFC9C9C9).withOpacity(0.50),
            const Color(0xFFE7E7E7).withOpacity(0.40),
            const Color(0xFFFFE8E8).withOpacity(0.60),
          ],
        )
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          // Ensure this is transparent to see the Container underneath
          backgroundColor: Colors.transparent,
          foregroundColor: textColor ?? Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12.0 : 18.0,
            vertical: compact ? 8.0 : 10.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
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
              style: customTextStyle ??
                  AyarTheme.body.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.0,
                    color: textColor ?? Colors.white,
                  ),
            ),
          ],
        ),
      ),
    );

    if (compact) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 90.0),
        child: button,
      );
    }
    return button;
  }
}
