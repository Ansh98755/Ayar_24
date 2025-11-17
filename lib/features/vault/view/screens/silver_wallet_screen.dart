import 'package:ayar_app/features/vault/view/widgets/vault_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class SilverWalletScreen extends StatelessWidget {
  const SilverWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return VaultSectionScaffold(
      title: 'Silver Wallet',
      headerAction: VaultHeaderActionButton(label: 'Buy Silver', onTap: () {}),
      children: const [
        _SilverBalanceCard(
          title: 'Silver Balance',
          balanceText: '200.000 gm',
          fieldValue: '0.000',
          fieldSuffix: 'gm',
        ),
        SizedBox(height: 16),
        _PriceActionRow(
          label: 'Buy Price',
          price: '00.600 KD',
          directionIcon: Icons.arrow_drop_up,
          buttonLabel: 'Buy',
          filled: true,
        ),
        SizedBox(height: 8),
        _PriceActionRow(
          label: 'Sell Price',
          price: '00.500 KD',
          directionIcon: Icons.arrow_drop_up,
          buttonLabel: 'Sell',
          filled: false,
        ),
        SizedBox(height: 24),
        _SectionTitle('Transactions'),
        SizedBox(height: 12),
        _TradeTransactionCard(
          weight: '- 2.50 Grams',
          value: '100.250 KD',
          rate: '43.120 KD',
          time: '10:23:23 PM',
          date: '18/10/2025',
          status: 'Purchase Successful',
          statusColor: Color(0xFFEF4444),
          statusIcon: Icons.remove,
        ),
      ],
    );
  }
}

class _SilverBalanceCard extends StatelessWidget {
  const _SilverBalanceCard({
    required this.title,
    required this.balanceText,
    required this.fieldValue,
    required this.fieldSuffix,
  });

  final String title;
  final String balanceText;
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
                title,
                style: AyarTheme.body.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const Spacer(),
              Text(
                balanceText,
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

class _PriceActionRow extends StatelessWidget {
  const _PriceActionRow({
    required this.label,
    required this.price,
    required this.directionIcon,
    required this.buttonLabel,
    this.filled = true,
  });

  final String label;
  final String price;
  final IconData directionIcon;
  final String buttonLabel;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    const cardBg = Color(0xFF2A2A2E);

    final labelStyle = AyarTheme.hint.copyWith(
      color: Colors.white.withOpacity(0.7),
      fontSize: 11,
    );
    final priceStyle = AyarTheme.body.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(price, style: priceStyle),
                    const SizedBox(width: 4),
                    Icon(
                      directionIcon,
                      size: 20,
                      color: const Color(0xFF22C55E),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            width: 90,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: filled ? AyarTheme.gold : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AyarTheme.gold, width: 1.2),
              ),
              child: Center(
                child: Text(
                  buttonLabel,
                  style: AyarTheme.body.copyWith(
                    color: filled ? AyarTheme.charcoal : Colors.white,
                    fontWeight: FontWeight.w600,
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
    required this.time,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
  });

  final String weight;
  final String value;
  final String rate;
  final String time;
  final String date;
  final String status;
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
              topLabel: 'Weight',
              topValue: weight,
              bottomLabel: 'Time',
              bottomValue: time,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _InfoColumn(
              topLabel: 'Value',
              topValue: value,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Rate', style: labelStyle),
                        const SizedBox(height: 2),
                        Text(rate, style: valueStyle),
                      ],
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AyarTheme.title);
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
