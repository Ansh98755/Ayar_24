import 'package:ayar_app/features/vault/view/widgets/vault_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class FundWalletScreen extends StatelessWidget {
  const FundWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return VaultSectionScaffold(
      title: 'Fund Wallet',
      headerAction: VaultHeaderActionButton(label: 'Add Funds', onTap: () {}),
      children: const [
        _FundBalanceCard(
          amountLabel: 'Balance',
          amountText: '0.000 KWD',
          fieldValue: '0.000',
          fieldSuffix: 'KD',
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _WalletActionButton(label: 'Add Funds', filled: false),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _WalletActionButton(label: 'Withdraw', filled: true),
            ),
          ],
        ),
        SizedBox(height: 24),
        _SectionTitle('Transactions'),
        SizedBox(height: 12),
        _FundTransactionCard(
          amount: '500.450 KD',
          type: 'Silver Sold',
          volumeOrBank: '900.405 Gm',
          time: '10:23:23 PM',
          date: '18/10/2025',
          status: 'Credited',
          isVolume: true,
          statusColor: Color(0xFF22C55E),
          statusIcon: Icons.add,
        ),
        SizedBox(height: 12),
        _FundTransactionCard(
          amount: '500.450 KD',
          type: 'Withdrawal',
          volumeOrBank: 'ABK | 3****323',
          time: '10:23:23 PM',
          date: '18/10/2025',
          status: 'Successful',
          isVolume: false,
          statusColor: Color(0xFFEF4444),
          statusIcon: Icons.remove,
        ),
        SizedBox(height: 12),
        _FundTransactionCard(
          amount: '500.450 KD',
          type: 'Withdrawal',
          volumeOrBank: 'ABK | 3****323',
          time: '10:23:23 PM',
          date: '18/10/2025',
          status: 'Under Review',
          isVolume: false,
          statusColor: Color(0xFFFACC15),
          statusIcon: Icons.priority_high_rounded,
        ),
      ],
    );
  }
}

class _FundBalanceCard extends StatelessWidget {
  const _FundBalanceCard({
    required this.amountLabel,
    required this.amountText,
    required this.fieldValue,
    required this.fieldSuffix,
  });

  final String amountLabel;
  final String amountText;
  final String fieldValue;
  final String fieldSuffix;

  @override
  Widget build(BuildContext context) {
    const cardBg = Color(0xFF2A2A2E);
    const fieldBg = Color(0xFF1F1F23);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                amountLabel,
                style: AyarTheme.body.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const Spacer(),
              Text(
                amountText,
                style: AyarTheme.title.copyWith(
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: fieldBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    fieldValue,
                    style: AyarTheme.title.copyWith(fontSize: 20),
                  ),
                ),
                Text(
                  fieldSuffix,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white.withOpacity(0.7),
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
  const _WalletActionButton({required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return SizedBox(
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? AyarTheme.gold : Colors.transparent,
          borderRadius: radius,
          border: Border.all(color: AyarTheme.gold, width: 1.2),
        ),
        child: Center(
          child: Text(
            label,
            style: AyarTheme.body.copyWith(
              color: filled ? AyarTheme.charcoal : Colors.white,
              fontWeight: FontWeight.w600,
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
    return Text(text, style: AyarTheme.title);
  }
}

class _FundTransactionCard extends StatelessWidget {
  const _FundTransactionCard({
    required this.amount,
    required this.type,
    required this.volumeOrBank,
    required this.time,
    required this.date,
    required this.status,
    required this.isVolume,
    required this.statusColor,
    required this.statusIcon,
  });

  final String amount;
  final String type;
  final String volumeOrBank;
  final String time;
  final String date;
  final String status;
  final bool isVolume;
  final Color statusColor;
  final IconData statusIcon;

  @override
  Widget build(BuildContext context) {
    const cardBg = Color(0xFF2A2A2E);

    final labelStyle = AyarTheme.hint.copyWith(
      color: Colors.white.withOpacity(0.7),
      fontSize: 11,
    );
    final valueStyle = AyarTheme.body.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _InfoColumn(
              topLabel: 'Amount',
              topValue: amount,
              bottomLabel: 'Time',
              bottomValue: time,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _InfoColumn(
              topLabel: 'Type',
              topValue: type,
              bottomLabel: 'Date',
              bottomValue: date,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(isVolume ? 'Volume' : 'Bank', style: labelStyle),
                          const SizedBox(height: 2),
                          Text(
                            volumeOrBank,
                            style: valueStyle,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 26,
                      width: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: statusColor),
                      ),
                      child: Icon(statusIcon, size: 16, color: statusColor),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Status', style: labelStyle),
                const SizedBox(height: 2),
                Text(status, style: valueStyle, textAlign: TextAlign.right),
              ],
            ),
          ),
        ],
      ),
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
        const SizedBox(height: 8),
        Text(bottomLabel, style: labelStyle),
        const SizedBox(height: 2),
        Text(bottomValue, style: valueStyle),
      ],
    );
  }
}
