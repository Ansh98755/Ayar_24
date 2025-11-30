import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/price_trend.dart';

class TickerBadge extends StatelessWidget {
  const TickerBadge({
    super.key,
    required this.title,
    required this.trend,
  });

  final String title;
  final PriceTrend trend;

  @override
  Widget build(BuildContext context) {
    final isDown = trend == PriceTrend.down;
    final arrowColor = isDown ? AyarTheme.danger : AyarTheme.success;
    final arrowIcon = isDown ? Icons.arrow_drop_down : Icons.arrow_drop_up;

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE8A6), // Matching Figma Yellow
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AyarTheme.title.copyWith(
              color: const Color(0xFF2B2B2B),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Icon(arrowIcon, color: arrowColor, size: 24),
        ],
      ),
    );
  }
}

class GoldTickerRow extends StatelessWidget {
  const GoldTickerRow({super.key, required this.data});

  final MetalDashboardData data;

  @override
  Widget build(BuildContext context) {
    // Take first 4 stats or repeat if not enough
    final stats = data.stats.take(4).toList();
    
    return Row(
      children: [
        TickerBadge(title: 'Gold', trend: data.railTrend),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF353535), // Dark background
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (int i = 0; i < stats.length; i++) ...[
                  Expanded(
                    child: _TickerColumn(
                      label: stats[i].title,
                      value: stats[i].value,
                    ),
                  ),
                  if (i < stats.length - 1)
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withOpacity(0.1),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SilverTickerRow extends StatelessWidget {
  const SilverTickerRow({super.key, required this.data});

  final MetalDashboardData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TickerBadge(title: 'Silver', trend: data.railTrend),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF353535),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TickerColumn(
                    label: 'Buy Price',
                    value: data.buyQuote.value,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white.withOpacity(0.1),
                ),
                Expanded(
                  child: _TickerColumn(
                    label: 'Sell Price',
                    value: data.sellQuote.value,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TickerColumn extends StatelessWidget {
  const _TickerColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: AyarTheme.body.copyWith(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AyarTheme.title.copyWith(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
