import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/features/vault/view/screens/screens.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/gradient_wallet_card.dart';
import 'package:ayar_app/widgets/wallet_summary_card.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class VaultTab extends StatefulWidget {
  const VaultTab({super.key});

  @override
  State<VaultTab> createState() => _VaultTabState();
}

class _VaultTabState extends State<VaultTab> {
  bool _toggle = false;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey('vault-tab'),
      slivers: [
        MainScreenAppBarSliver(
          onRefresh: () => setState(() => _toggle = !_toggle),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: WalletSummaryCard(
              balance: _toggle ? '630.450 KD' : '625.450 KD',
              recentActivity: _toggle ? '+ 431.425' : '+ 431.225',
              actions: [
                _walletAction(
                  label: 'Add Funds',
                  icon: Icons.camera_alt,
                  onTap: () {},
                ),
                _walletPill('Total Credit', '43.500'),
                _walletPill('Total Debit', '43.500'),
                _walletPill('Withdrawn', '43.500'),
                TextButton(
                  onPressed:
                      () => _openVaultScreen(context, const FundWalletScreen()),
                  child: const Text('View Details'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                GradientWalletCard(
                  title: 'Gold Wallet',
                  available: '0.450 Gm',
                  perOunce: '4351.221 \$',
                  onViewDetails:
                      () => _openVaultScreen(context, const GoldWalletScreen()),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF9E17A), Color(0xFFF0C94A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  icon: Row(
                    children: const [
                      _InfoChip(label: 'Buy Price', value: '43.500'),
                      SizedBox(width: 8),
                      _InfoChip(label: 'Sell Price', value: '43.500'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientWalletCard(
                  title: 'Silver Wallet',
                  available: '0.450 Gm',
                  perOunce: '4351.221 \$',
                  onViewDetails:
                      () =>
                          _openVaultScreen(context, const SilverWalletScreen()),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE5E7EB), Color(0xFF9CA3AF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  icon: Row(
                    children: const [
                      _InfoChip(label: 'Buy Price', value: '43.500'),
                      SizedBox(width: 8),
                      _InfoChip(label: 'Sell Price', value: '43.500'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  Widget _walletAction({
    required String label,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        IconButton(onPressed: onTap, icon: Icon(icon, color: AyarTheme.gold)),
        Text(label, style: AyarTheme.hint),
      ],
    );
  }

  Widget _walletPill(String label, String value) {
    return Column(
      children: [
        Text(value, style: AyarTheme.title.copyWith(fontSize: 16)),
        Text(label, style: AyarTheme.hint),
      ],
    );
  }

  void _openVaultScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AyarTheme.body.copyWith(color: AyarTheme.charcoal),
          ),
          Text(
            value,
            style: AyarTheme.title.copyWith(color: AyarTheme.charcoal),
          ),
        ],
      ),
    );
  }
}
