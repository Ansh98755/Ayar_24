import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class QuoteValue {
  const QuoteValue({required this.label, required this.value});

  final String label;
  final String value;
}

class BuySellCard extends StatelessWidget {
  const BuySellCard({super.key, required this.buy, required this.sell});

  final QuoteValue buy;
  final QuoteValue sell;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AyarSpacing.lg),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(color: AyarTheme.outline.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _QuoteColumn(value: buy),
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: AyarSpacing.lg),
              color: AyarTheme.outline.withOpacity(0.25),
            ),
            _QuoteColumn(value: sell),
          ],
        ),
      ),
    );
  }
}

class _QuoteColumn extends StatelessWidget {
  const _QuoteColumn({required this.value});

  final QuoteValue value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value.label,
            style: AyarTheme.hint.copyWith(
              fontSize: 14,
              color: AyarTheme.textSecondary.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: AyarSpacing.xs),
          Text(
            value.value,
            style: AyarTheme.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
