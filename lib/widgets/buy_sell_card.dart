import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/price_trend.dart';

class QuoteValue {
  const QuoteValue({required this.label, required this.value});

  final String label;
  final String value;
}

class BuySellCard extends StatelessWidget {
  const BuySellCard({
    super.key,
    required this.buy,
    required this.sell,
    this.title,
    this.trend,
    this.borderRadius,
  });

  final QuoteValue buy;
  final QuoteValue sell;
  final String? title;
  final PriceTrend? trend;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AyarSpacing.lg,
        vertical: AyarSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: BorderRadius.circular(borderRadius ?? AyarRadii.lg),
        border: Border.all(color: AyarTheme.outline.withOpacity(0.25)),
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
            if (title != null) ...[
              _MetalBadge(title: title!, trend: trend),
              const SizedBox(width: AyarSpacing.sm),
            ],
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
              fontSize: 12,
              color: AyarTheme.textSecondary.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AyarSpacing.xs * 0.8),
          Text(
            value.value,
            style: AyarTheme.title.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetalBadge extends StatelessWidget {
  const _MetalBadge({required this.title, this.trend});

  final String title;
  final PriceTrend? trend;

  @override
  Widget build(BuildContext context) {
    final isDown = trend == PriceTrend.down;
    final arrowColor = isDown ? AyarTheme.danger : AyarTheme.success;
    final arrowIcon = isDown ? Icons.arrow_drop_down : Icons.arrow_drop_up;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AyarSpacing.md,
        vertical: AyarSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AyarTheme.gold,
        borderRadius: BorderRadius.circular(AyarRadii.md),
        border: Border.all(color: AyarTheme.gold.withOpacity(0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AyarTheme.title.copyWith(
              fontSize: 14,
              color: AyarTheme.charcoal,
            ),
          ),
          const SizedBox(width: 4),
          Icon(arrowIcon, color: arrowColor, size: 18),
        ],
      ),
    );
  }
}
