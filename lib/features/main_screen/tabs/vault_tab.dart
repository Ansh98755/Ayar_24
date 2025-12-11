import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/vault/view/screens/screens.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/price_trend_icon.dart';

class VaultTab extends StatefulWidget {
  const VaultTab({super.key});

  @override
  State<VaultTab> createState() => _VaultTabState();
}

class _VaultTabState extends State<VaultTab> {
  bool _toggle = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MainScreenAppBar(
          onRefresh: () => setState(() => _toggle = !_toggle),
        ),
        Expanded(
          child: CustomScrollView(
            key: const PageStorageKey('vault-tab'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _FundCard(
                      balance: _toggle ? '630.450 KD' : '625.450 KD',
                      movement: _toggle ? '+ 431.425' : '+ 431.225',
                      onDetails: () =>
                          _openVaultScreen(context, const FundWalletScreen()),
                    ),
                    const SizedBox(height: 16),
                    _PreciousCard(
                      title: 'Gold Wallet',
                      asset: 'assets/images/cards/gold_wallet_card.png',
                      available: '0.450 Gm',
                      perOunce: '4351.221 \$',
                      onDetails: () =>
                          _openVaultScreen(context, const GoldWalletScreen()),
                      actionLabel: 'Add Gold',
                      textColor: Colors.black87,
                      labelColor: Colors.black54,
                      detailButtonBg: Colors.black.withOpacity(0.05),
                      detailButtonText: Colors.black87,
                      detailButtonIconColor: Colors.black87,
                    ),
                    const SizedBox(height: 16),
                    _PreciousCard(
                      title: 'Silver Wallet',
                      asset: 'assets/images/cards/silver_wallet_card.png',
                      available: '0.450 Gm',
                      perOunce: '4351.221 \$',
                      onDetails: () => _openVaultScreen(
                        context,
                        const SilverWalletScreen(),
                      ),
                      actionLabel: 'Add Silver',
                    ),
                    const SizedBox(height: 120),
                  ]),
                ),
              ),
            ],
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
  });

  final String balance;
  final String movement;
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
                    fontSize: 18,
                    color: Colors.white,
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
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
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
          const SizedBox(height: 8),
          Text(
            'Recent Transaction',
            style: AyarTheme.body.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            movement,
            style: AyarTheme.title.copyWith(fontSize: 16, color: Colors.white),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            child: Row(
              children: [
                _VaultActionCircle(
                  label: 'Add Funds',
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: AyarTheme.charcoal,
                  circleBackground: Colors.white,
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 12),
                _VaultStatCircle(
                  label: 'Total Credit',
                  value: '43.500',
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(fontSize: 10),
                ),
                const SizedBox(width: 12),
                _VaultStatCircle(
                  label: 'Total Debit',
                  value: '43.500',
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(fontSize: 10),
                ),
                const SizedBox(width: 12),
                _VaultStatCircle(
                  label: 'Total Withdraw',
                  value: '43.500',
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(fontSize: 10),
                ),
                const SizedBox(width: 12),
                _VaultDetailButton(
                  onPressed: onDetails,
                  compact: true,
                  backgroundColor: Colors.white.withOpacity(0.18),
                  textColor: Colors.white,
                  iconColor: Colors.white,
                ),
              ],
            ),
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
    this.textColor = Colors.white,
    this.labelColor,
    this.detailButtonBg,
    this.detailButtonText,
    this.detailButtonIconColor,
  });

  final String title;
  final String asset;
  final String available;
  final String perOunce;
  final VoidCallback onDetails;
  final String actionLabel;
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
                    fontSize: 18,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    available,
                    style: AyarTheme.title.copyWith(
                      fontSize: 20,
                      color: textColor,
                    ),
                  ),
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
          const SizedBox(height: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Per Ounce',
                style: AyarTheme.body.copyWith(
                  color: labelColor ?? Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    perOunce,
                    style: AyarTheme.title.copyWith(
                      fontSize: 21,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  PriceTrendIcon(up: true, size: 18, key: ValueKey('vault-oz')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            child: Row(
              children: [
                _VaultActionCircle(
                  label: actionLabel,
                  icon: Icons.account_balance_rounded,
                  iconColor: AyarTheme.charcoal,
                  circleBackground: Colors.white.withOpacity(0.9),
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(
                    color: labelColor ?? Colors.white70,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 10),
                _VaultStatCircle(
                  label: 'Buy Price',
                  value: '43.500',
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(fontSize: 10),
                ),
                const SizedBox(width: 10),
                _VaultStatCircle(
                  label: 'Sell Price',
                  value: '43.500',
                  size: 46,
                  labelStyle: AyarTheme.hint.copyWith(fontSize: 10),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 46,
                  child: _VaultDetailButton(
                    onPressed: onDetails,
                    compact: true,
                    backgroundColor:
                        detailButtonBg ?? Colors.white.withOpacity(0.2),
                    textColor:
                        detailButtonText ?? Colors.black.withOpacity(0.75),
                    iconColor:
                        detailButtonIconColor ?? Colors.black.withOpacity(0.6),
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
    final borderRadius = BorderRadius.circular(30);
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
          padding: const EdgeInsets.all(18),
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
    required this.icon,
    this.iconColor = AyarTheme.gold,
    this.circleBackground,
    this.size = 52,
    this.labelStyle,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color? circleBackground;
  final double size;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: circleBackground ?? Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Center(child: Icon(icon, color: iconColor, size: 18)),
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

class _VaultStatCircle extends StatelessWidget {
  const _VaultStatCircle({
    required this.label,
    required this.value,
    this.size = 52,
    this.labelStyle,
  });

  final String label;
  final String value;
  final double size;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AyarTheme.title.copyWith(
                color: Colors.white,
                fontSize: 14,
              ),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
