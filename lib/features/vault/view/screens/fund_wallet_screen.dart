import 'package:ayar_app/features/vault/view/widgets/vault_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class FundWalletScreen extends StatelessWidget {
  const FundWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return VaultSectionScaffold(
      title: 'Fund Wallet',
      children: const [
        _FundBalanceCard(
          amountLabel: 'Balance',
          amountText: '0.000 KWD',
          fieldValue: '0.000',
          fieldSuffix: 'KD',
        ),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _WalletActionButton(label: 'Add Funds', filled: false),
            ),
            SizedBox(width: 14),
            Expanded(
              child: _WalletActionButton(label: 'Withdraw', filled: true),
            ),
          ],
        ),
        SizedBox(height: 28),
        _SectionTitle('Transactions'),
        SizedBox(height: 16),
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
        SizedBox(height: 14),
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
        SizedBox(height: 14),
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
    final labelStyle = AyarTheme.body.copyWith(
      color: Colors.white.withOpacity(0.7),
      letterSpacing: 0.3,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3F3B43), Color(0xFF232124)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                amountLabel.toUpperCase(),
                style: labelStyle.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                amountText,
                style: AyarTheme.title.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1B1F),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    fieldValue,
                    style: AyarTheme.title.copyWith(
                      fontSize: 26,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                Text(
                  fieldSuffix,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 14,
                    letterSpacing: 0.4,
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
    final radius = BorderRadius.circular(20);

    return SizedBox(
      height: 54,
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
                  ? [
                    BoxShadow(
                      color: AyarTheme.gold.withOpacity(0.4),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ]
                  : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
        ),
        child: Center(
          child: Text(
            label,
            style: AyarTheme.body.copyWith(
              color: filled ? AyarTheme.charcoal : Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 15,
              letterSpacing: 0.4,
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
      text,
      style: AyarTheme.title.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    );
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
    final labelStyle = AyarTheme.hint.copyWith(
      color: Colors.white.withOpacity(0.7),
      fontSize: 11.5,
      letterSpacing: 0.2,
      height: 1.3,
    );
    final valueStyle = AyarTheme.body.copyWith(
      fontSize: 13.5,
      color: Colors.white,
      fontWeight: FontWeight.w500,
      height: 1.35,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF3D3B3F),
        borderRadius: BorderRadius.circular(18),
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
          const SizedBox(width: 16),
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
          const SizedBox(width: 16),
          Expanded(
            child: _TrailingTransactionInfo(
              isVolume: isVolume,
              volumeOrBank: volumeOrBank,
              status: status,
              statusColor: statusColor,
              statusIcon: statusIcon,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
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
        const SizedBox(height: 6),
        Text(topValue, style: valueStyle),
        const SizedBox(height: 14),
        Text(bottomLabel, style: labelStyle),
        const SizedBox(height: 6),
        Text(bottomValue, style: valueStyle),
      ],
    );
  }
}

class _TrailingTransactionInfo extends StatelessWidget {
  const _TrailingTransactionInfo({
    required this.isVolume,
    required this.volumeOrBank,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
    required this.labelStyle,
    required this.valueStyle,
  });

  final bool isVolume;
  final String volumeOrBank;
  final String status;
  final Color statusColor;
  final IconData statusIcon;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isVolume ? 'Volume' : 'Bank', style: labelStyle),
                  const SizedBox(height: 6),
                  Text(
                    volumeOrBank,
                    style: valueStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _StatusIndicator(color: statusColor, icon: statusIcon),
          ],
        ),
        const SizedBox(height: 14),
        Text('Status', style: labelStyle),
        const SizedBox(height: 6),
        Text(status, style: valueStyle),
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
      height: 26,
      width: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.2),
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }
}
