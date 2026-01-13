import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:ayar_app/widgets/stats_row.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TickerBadge extends StatelessWidget {
  const TickerBadge({super.key, required this.title, required this.trend});

  final String title;
  final PriceTrend trend;

  @override
  Widget build(BuildContext context) {
    final isDown = trend == PriceTrend.down;
    final arrowColor = isDown ? AyarTheme.danger : AyarTheme.success;
    final arrowIcon = isDown ? Icons.arrow_drop_down : Icons.arrow_drop_up;

    return Container(
      height: 60.h, // Responsive height based on Figma design (440x956)
      padding: EdgeInsets.symmetric(horizontal: 16.w), // Responsive padding
      decoration: BoxDecoration(
        color: const Color(0xFFFBE8A6), // Matching Figma Yellow
        borderRadius: BorderRadius.circular(12.r), // Responsive radius
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AyarTheme.title.copyWith(
              color: const Color(0xFF2B2B2B),
              fontSize: 24.sp, // Increased from 20.sp for better readability
              fontWeight: FontWeight.w700,
              height: 0.9, // Maintain line-height ratio
              letterSpacing: 0,
            ),
          ),
          SizedBox(width: 1.w), // Responsive spacing
          Icon(
            arrowIcon,
            color: arrowColor,
            size:
                36.w, // Increased from 32.w to match larger text (24px font size)
          ), // Match text height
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
    // Filter out empty stats - show ALL valid stats, no limit
    // Only filter out truly empty or placeholder stats, not zero values
    final validStats =
        data.stats
            .where(
              (stat) =>
                  stat.title.trim().isNotEmpty &&
                  stat.value.trim().isNotEmpty &&
                  stat.title.trim() != '-' &&
                  stat.value.trim() != '-',
            )
            .toList();

    // If no valid stats, try to use buyQuote as fallback or show placeholder
    List<StatsItem> statsToShow;
    if (validStats.isEmpty) {
      // Use buy quote as a single stat if available
      if (data.buyQuote.value.isNotEmpty) {
        statsToShow = [StatsItem(title: '24K', value: data.buyQuote.value)];
      } else if (data.spot.price > 0) {
        // Use spot price as fallback
        statsToShow = [
          StatsItem(
            title: '24K',
            value: '${data.spot.price.toStringAsFixed(3)} KD',
          ),
        ];
      } else {
        // Final fallback - show placeholder (this should be visible)
        statsToShow = [StatsItem(title: '24K', value: '0.000 KD')];
      }
    } else {
      statsToShow = validStats;
    }

    return Row(
      children: [
        TickerBadge(title: 'Gold', trend: data.railTrend),
        SizedBox(width: 8.w), // Responsive spacing
        Expanded(
          child: Container(
            height: 60.h, // Responsive height
            padding: EdgeInsets.symmetric(
              horizontal: 8.w,
              vertical: 4.h,
            ), // Responsive padding
            decoration: BoxDecoration(
              color: const Color(0xFF353535), // Dark background
              borderRadius: BorderRadius.circular(12.r), // Responsive radius
            ),
            child:
                statsToShow.isEmpty ||
                        statsToShow.every(
                          (s) => s.title.isEmpty || s.value.isEmpty,
                        )
                    ? Center(
                      child: Text(
                        'Loading prices...',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontSize:
                              18.sp, // Increased from 14.sp for better readability
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                    : LayoutBuilder(
                      builder: (context, constraints) {
                        // Calculate available width (subtract padding: 8*2 = 16)
                        final availableWidth = constraints.maxWidth - 16.w;
                        final itemCount = statsToShow.length;
                        // Calculate divider count and width (1px each + margins: 4*2 = 8px each)
                        final dividerCount = itemCount > 1 ? itemCount - 1 : 0;
                        final dividerWidth =
                            dividerCount *
                            (1.w + 8.w); // Responsive width + margin

                        // Calculate width per item
                        final widthPerItem =
                            (availableWidth - dividerWidth) / itemCount;

                        // Determine responsive font size based on available width per item
                        // Base size scales with screen using ScreenUtil, then adjusts for available width
                        final baseFontSize = 24.sp;
                        double fontSize = baseFontSize;
                        // More aggressive scaling to prevent overflow with larger base size
                        if (widthPerItem < 50.w) {
                          fontSize =
                              baseFontSize *
                              0.65; // 65% of base for very tight spaces
                        } else if (widthPerItem < 60.w) {
                          fontSize = baseFontSize * 0.70; // 70% of base
                        } else if (widthPerItem < 70.w) {
                          fontSize = baseFontSize * 0.75; // 75% of base
                        } else if (widthPerItem < 80.w) {
                          fontSize = baseFontSize * 0.83; // 83% of base
                        } else if (widthPerItem < 90.w) {
                          fontSize = baseFontSize * 0.90; // 90% of base
                        } else if (widthPerItem < 100.w) {
                          fontSize = baseFontSize * 0.96; // 96% of base
                        }
                        // Clamp to ensure readability - adjusted for 24.sp base
                        fontSize = fontSize.clamp(14.sp, 24.sp);

                        // Calculate divider spacing (reduce if very tight)
                        final dividerSpacing = widthPerItem < 60.w ? 2.w : 4.w;

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            for (int i = 0; i < statsToShow.length; i++) ...[
                              Expanded(
                                child: _TickerColumn(
                                  label:
                                      statsToShow[i].title.isNotEmpty
                                          ? statsToShow[i].title
                                          : '24K',
                                  value:
                                      statsToShow[i].value.isNotEmpty
                                          ? statsToShow[i].value
                                          : '0.000 KD',
                                  fontSize: fontSize,
                                ),
                              ),
                              if (i < statsToShow.length - 1)
                                Container(
                                  width: 1.w, // Responsive divider width
                                  height: 40.h, // Responsive divider height
                                  margin: EdgeInsets.symmetric(
                                    vertical:
                                        10.h, // Responsive vertical margin
                                    horizontal: dividerSpacing,
                                  ),
                                  color: Colors.white.withOpacity(0.1),
                                ),
                            ],
                          ],
                        );
                      },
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
        SizedBox(width: 8.w), // Responsive spacing
        Expanded(
          child: Container(
            height: 60.h, // Responsive height
            padding: EdgeInsets.symmetric(
              horizontal: 16.w,
            ), // Responsive padding
            decoration: BoxDecoration(
              color: const Color(0xFF353535),
              borderRadius: BorderRadius.circular(12.r), // Responsive radius
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TickerColumn(
                    label: 'Buy Price',
                    value: data.buyQuote.value,
                    fontSize:
                        20.2.sp, // Increased by 1% from 20.sp (20 * 1.01 = 20.2)
                  ),
                ),
                Container(
                  width: 1.w,
                  height: 30.h,
                  color: Colors.white.withOpacity(0.1),
                ),
                Expanded(
                  child: _TickerColumn(
                    label: 'Sell Price',
                    value: data.sellQuote.value,
                    fontSize:
                        20.2.sp, // Increased by 1% from 20.sp (20 * 1.01 = 20.2)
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
  const _TickerColumn({
    required this.label,
    required this.value,
    this.fontSize,
  });

  final String label;
  final String value;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    // Use provided fontSize or default responsive size from ScreenUtil
    // Increased by 1% from 20.sp to 20.2.sp (20 * 1.01 = 20.2)
    final effectiveFontSize = fontSize ?? 20.2.sp;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              color: Colors.white70,
              fontSize: effectiveFontSize,
              fontWeight: FontWeight.w700,
              height:
                  1.125, // 18px line-height / 16px font-size (maintains ratio for all sizes)
              letterSpacing: 0,
            ),
          ),
        ),
        SizedBox(
          height: effectiveFontSize < 14.sp ? 1.h : 2.h,
        ), // Responsive spacing
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              color: Colors.white,
              fontSize: effectiveFontSize,
              fontWeight: FontWeight.w700,
              height:
                  1.125, // 18px line-height / 16px font-size (maintains ratio for all sizes)
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}
