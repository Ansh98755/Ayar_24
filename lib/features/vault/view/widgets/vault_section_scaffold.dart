import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class VaultSectionScaffold extends StatelessWidget {
  const VaultSectionScaffold({
    super.key,
    required this.title,
    required this.children,
    this.headerAction,
    this.onRefresh,
    this.refreshLabel,
    this.countdownSeconds,
  });

  final String title;
  final List<Widget> children;
  final Widget? headerAction;
  final VoidCallback? onRefresh;
  final String? refreshLabel;
  final int? countdownSeconds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: AyarAppBar(
                onRefresh: onRefresh,
                refreshLabel: refreshLabel ?? 'Refreshed Prices in 15 Secs',
                countdownSeconds: countdownSeconds,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SubAppBar(
                onBack: () => Navigator.of(context).maybePop(),
                showFilter: false,
                showCart: false,
                centerContent:
                    title == 'Fund Wallet'
                        ? SubAppBarCenter(
                          title: '',
                          leadingIcon: _FundWalletTitle(),
                          trailingWidget: headerAction,
                        )
                        : title == 'Gold Wallet'
                        ? SubAppBarCenter(
                          title: '',
                          leadingIcon: _GoldWalletTitle(),
                          trailingWidget: headerAction,
                        )
                        : title == 'Silver Wallet'
                        ? SubAppBarCenter(
                          title: '',
                          leadingIcon: _SilverWalletTitle(),
                          trailingWidget: headerAction,
                        )
                        : SubAppBarCenter(
                          title: title,
                          trailingWidget: headerAction,
                        ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FundWalletTitle extends StatelessWidget {
  const _FundWalletTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/icons/line_icon1.png',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/fund_wallet_icon.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Text(
          'FUND WALLET',
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 28,
            height: 1.0, // 100% line-height
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/line_icon2.png',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}

class _GoldWalletTitle extends StatelessWidget {
  const _GoldWalletTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/icons/line_icon1.png',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/gold_wallet_icon.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Text(
          'GOLD WALLET',
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 28,
            height: 1.0,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/line_icon2.png',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}

class _SilverWalletTitle extends StatelessWidget {
  const _SilverWalletTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/icons/line_icon1.png',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/silver_wallet_icon.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Text(
          'SILVER WALLET',
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 28,
            height: 1.0,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/line_icon2.png',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}

class VaultHeaderActionButton extends StatelessWidget {
  const VaultHeaderActionButton({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: AyarTheme.gold,
        foregroundColor: AyarTheme.charcoal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        style: AyarTheme.body.copyWith(
          color: AyarTheme.charcoal,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
