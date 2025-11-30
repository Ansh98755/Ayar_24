import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_line_chart.dart';
import 'package:ayar_app/widgets/buy_sell_card.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:ayar_app/widgets/stats_row.dart';

enum MetalType { gold, silver }

extension MetalTypeX on MetalType {
  String get label => this == MetalType.gold ? 'Gold' : 'Silver';
  int get apiId => this == MetalType.gold ? 1 : 2;
  String get ticker => this == MetalType.gold ? 'XAU/KWD' : 'XAG/KWD';
  String get spotTitle =>
      this == MetalType.gold
          ? 'Gold Spot / Kuwaiti Dinar'
          : 'Silver / Kuwaiti Dinar';
}

enum ChartRange { tenMinutes, oneHour, sixHours, twelveHours, oneDay, sevenDays }

extension ChartRangeX on ChartRange {
  String get label {
    switch (this) {
      case ChartRange.tenMinutes:
        return '10m';
      case ChartRange.oneHour:
        return '1 H';
      case ChartRange.sixHours:
        return '6 H';
      case ChartRange.twelveHours:
        return '12 H';
      case ChartRange.oneDay:
        return '1 D';
      case ChartRange.sevenDays:
        return '7 D';
    }
  }

  /// Backend accepts: 10m, 1h, 6h, 12h, 1d, 3d, 7d.
  String get apiParam {
    switch (this) {
      case ChartRange.tenMinutes:
        return '10m';
      case ChartRange.oneHour:
        return '1h';
      case ChartRange.sixHours:
        return '6h';
      case ChartRange.twelveHours:
        return '12h';
      case ChartRange.oneDay:
        return '1d';
      case ChartRange.sevenDays:
        return '7d';
    }
  }
}

class MetalPriceEntry {
  const MetalPriceEntry({
    required this.purityType,
    required this.valueLabel,
    required this.hasPriceIncreased,
    required this.numericValue,
  });

  final String purityType;
  final String valueLabel;
  final bool hasPriceIncreased;
  final double numericValue;
}

class MetalPricesPayload {
  const MetalPricesPayload({required this.gold, required this.silver});

  final List<MetalPriceEntry> gold;
  final List<MetalPriceEntry> silver;
}

class MetalHistoryPoint {
  const MetalHistoryPoint({required this.time, required this.value});

  final DateTime time;
  final double value;
}

class SpotInfo {
  const SpotInfo({
    required this.title,
    required this.ticker,
    required this.vendor,
    required this.price,
    required this.currency,
    required this.deltaValue,
    required this.deltaPercent,
    required this.trend,
    required this.timestamp,
    this.icon,
    this.iconColor,
  });

  final String title;
  final String ticker;
  final String vendor;
  final double price;
  final String currency;
  final double deltaValue;
  final double deltaPercent;
  final PriceTrend trend;
  final String timestamp;
  final IconData? icon;
  final Color? iconColor;
}

class MetalDashboardData {
  const MetalDashboardData({
    required this.spot,
    required this.stats,
    required this.buyQuote,
    required this.sellQuote,
    required this.chartSeries,
    required this.railTrend,
  });

  final SpotInfo spot;
  final List<StatsItem> stats;
  final QuoteValue buyQuote;
  final QuoteValue sellQuote;
  final Map<ChartRange, List<ChartPoint>> chartSeries;
  final PriceTrend railTrend;
}
