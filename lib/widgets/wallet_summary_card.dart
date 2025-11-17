import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class WalletSummaryCard extends StatelessWidget {
  const WalletSummaryCard({
    super.key,
    required this.balance,
    required this.recentActivity,
    required this.actions,
  });

  final String balance;
  final String recentActivity;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Fund Wallet', style: AyarTheme.title.copyWith(fontSize: 18)),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(balance, style: AyarTheme.title.copyWith(fontSize: 20)),
                  Text('Available', style: AyarTheme.body),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Recent Transaction $recentActivity', style: AyarTheme.hint),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: actions,
          ),
        ],
      ),
    );
  }
}
