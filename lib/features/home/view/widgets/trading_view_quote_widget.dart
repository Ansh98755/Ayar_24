import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:flutter/material.dart' hide Text;

class TradingViewQuoteWidget extends StatelessWidget {
  const TradingViewQuoteWidget({
    super.key,
    required this.data,
    required this.metal,
  });

  final MetalDashboardData data;
  final MetalType metal;

  @override
  Widget build(BuildContext context) {
    final spot = data.spot;
    final isUp = spot.trend == PriceTrend.up;
    final trendColor = isUp ? AyarTheme.success : AyarTheme.danger;
    final accent =
        metal == MetalType.gold
            ? const Color(0xFFB78C2C)
            : const Color(0xFFA4A2B5);
    final title =
        metal == MetalType.gold
            ? 'Gold Spot / U.S. Dollar'
            : 'Silver / U.S. Dollar';
    final priceLabel = _formatPrice(spot.price);
    final deltaLabel = _formatPrice(spot.deltaValue.abs());
    final percentLabel = spot.deltaPercent.abs().toStringAsFixed(2);
    final icon =
        spot.icon ??
        (metal == MetalType.gold ? Icons.inventory_2_rounded : Icons.diamond);

    return SizedBox(
      width: 340,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE1E3E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: AyarTheme.title.copyWith(
                            color: AyarTheme.charcoal,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF2ECC71),
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _metaLine(spot),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AyarTheme.body.copyWith(
                      color: AyarTheme.textSecondary.withOpacity(0.9),
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          '$priceLabel ${spot.currency}',
                          style: AyarTheme.title.copyWith(
                            color: AyarTheme.charcoal,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                            color: trendColor,
                            size: 24,
                          ),
                          Text(
                            '${isUp ? '+' : '-'}$deltaLabel ${spot.currency}',
                            style: AyarTheme.body.copyWith(
                              color: trendColor,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${isUp ? '+' : '-'}$percentLabel%',
                            style: AyarTheme.body.copyWith(
                              color: trendColor,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    spot.timestamp,
                    style: AyarTheme.body.copyWith(
                      color: AyarTheme.textSecondary.withOpacity(0.8),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _metaLine(SpotInfo spot) {
    final parts = <String>[];
    if (spot.ticker.isNotEmpty) parts.add(spot.ticker.replaceAll('/', ' / '));
    if (spot.vendor.isNotEmpty) parts.add(spot.vendor);
    return parts.isEmpty ? '' : parts.join(' • ');
  }

  String _formatPrice(double value) {
    final fixed = value.toStringAsFixed(3);
    final parts = fixed.split('.');
    final intPart = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    if (parts.length == 1) return intPart;
    return '$intPart.${parts[1]}';
  }
}
