import 'dart:async';

import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/home/providers/home_providers.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar_sliver.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_line_chart.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/buy_sell_card.dart';
import 'package:ayar_app/widgets/price_spot_card.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:ayar_app/widgets/segmented_pills.dart';
import 'package:ayar_app/widgets/stats_row.dart';
import 'package:ayar_app/features/home/view/widgets/quick_buy_category_card.dart';
import 'package:ayar_app/widgets/weight_carousel.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  MetalType _selectedMetal = MetalType.gold;
  ChartRange _selectedRange = ChartRange.tenMinutes;
  int _secondsRemaining = AyarSizes.refreshCountdownSecs;
  bool _isLoading = false;
  bool _hasError = false;
  bool _failNextRequest = false;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining == 0) {
          _secondsRemaining = AyarSizes.refreshCountdownSecs;
        } else {
          _secondsRemaining--;
        }
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _onRefresh() {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = _failNextRequest;
        _failNextRequest = !_failNextRequest;
        _secondsRemaining = AyarSizes.refreshCountdownSecs;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final MetalDashboardData selectedData = _metalData[_selectedMetal]!;
    final MediaQueryData mediaQuery = MediaQuery.of(context);

    return CustomScrollView(
      key: const PageStorageKey('home-tab'),
      slivers: [
        MainScreenAppBarSliver(
          onRefresh: _onRefresh,
          onBellTap: () => NotificationLauncher.open(context),
          onGoldTap: () => GoldGptBottomSheet.show(context),
          countdownSeconds: _secondsRemaining,
        ),
        SliverToBoxAdapter(
          child: AnimatedSwitcher(
            duration: AyarDurations.fast,
            child:
                _hasError
                    ? Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AyarSpacing.lg,
                        vertical: AyarSpacing.sm,
                      ),
                      child: _ErrorBanner(onRetry: _onRefresh),
                    )
                    : const SizedBox.shrink(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AyarSpacing.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: AyarDurations.fast,
              child:
                  _isLoading
                      ? _SpotSkeleton(key: const ValueKey('spot-loading'))
                      : _SpotRow(selected: _selectedMetal, data: _metalData),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AyarSpacing.lg,
            AyarSpacing.xl,
            AyarSpacing.lg,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: AyarDurations.fast,
              child:
                  _isLoading
                      ? const _StatsSkeleton()
                      : _MetalStatsRow(
                        selected: _selectedMetal,
                        onMetalChanged: (metal) {
                          setState(() => _selectedMetal = metal);
                        },
                      ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AyarSpacing.lg,
            AyarSpacing.xl,
            AyarSpacing.lg,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: AyarDurations.fast,
              child:
                  _isLoading
                      ? const _BuySellSkeleton()
                      : BuySellCard(
                        buy: selectedData.buyQuote,
                        sell: selectedData.sellQuote,
                      ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AyarSpacing.lg,
            AyarSpacing.xl,
            AyarSpacing.lg,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: AyarDurations.fast,
              child:
                  _isLoading
                      ? const _ChartSkeleton()
                      : _ChartCard(
                        selectedRange: _selectedRange,
                        onRangeChanged: (range) {
                          setState(() => _selectedRange = range);
                        },
                        points: selectedData.chartSeries[_selectedRange]!,
                      ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AyarSpacing.lg,
            AyarSpacing.xl,
            AyarSpacing.lg,
            AyarSpacing.xl, // Added bottom padding
          ),
          sliver: Consumer(
            builder: (context, ref, _) {
              final quickBuyAsync = ref.watch(quickBuyItemsProvider);
              return quickBuyAsync.when(
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator(color: AyarTheme.gold)),
                ),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                data: (items) {
                  if (items.isEmpty) {
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  }
                  return SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AyarSpacing.md,
                      crossAxisSpacing: AyarSpacing.md,
                      childAspectRatio: 0.9, // Slightly shorter cards
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = items[index];
                        return QuickBuyCategoryCard(
                          item: item,
                          onAddToCart: (product) {
                            cartController.add(product);
                          },
                          onBuyNow:
                              (product) => cartController.add(product),
                          onDecrement:
                              (product) => cartController.decrement(product),
                        );
                      },
                      childCount: items.length,
                    ),
                  );
                },
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: mediaQuery.viewPadding.bottom + AyarSizes.bottomSpacer,
          ),
        ),
      ],
    );
  }
}

class _SpotRow extends StatelessWidget {
  const _SpotRow({required this.selected, required this.data});

  final MetalType selected;
  final Map<MetalType, MetalDashboardData> data;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final metal in MetalType.values) ...[
          Expanded(
            child: PriceSpotCard(
              key: ValueKey('spot-${metal.name}'),
              title: data[metal]!.spot.title,
              ticker: data[metal]!.spot.ticker,
              vendor: data[metal]!.spot.vendor,
              price: data[metal]!.spot.price,
              currency: data[metal]!.spot.currency,
              deltaValue: data[metal]!.spot.deltaValue,
              deltaPercent: data[metal]!.spot.deltaPercent,
              trend: data[metal]!.spot.trend,
              timestamp: data[metal]!.spot.timestamp,
              icon: data[metal]!.spot.icon,
              iconBackground: data[metal]!.spot.iconColor,
              highlighted: metal == selected,
            ),
          ),
          if (metal != MetalType.values.last)
            const SizedBox(width: AyarSpacing.lg),
        ],
      ],
    );
  }
}

class _SpotSkeleton extends StatelessWidget {
  const _SpotSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: AyarShimmer.box(height: AyarSizes.spotCardHeight)),
        const SizedBox(width: AyarSpacing.lg),
        Expanded(child: AyarShimmer.box(height: AyarSizes.spotCardHeight)),
      ],
    );
  }
}

class _MetalStatsRow extends StatelessWidget {
  const _MetalStatsRow({required this.selected, required this.onMetalChanged});

  final MetalType selected;
  final ValueChanged<MetalType> onMetalChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final metal in MetalType.values) ...[
          _MetalOverviewTile(
            metal: metal,
            trend: _metalData[metal]!.railTrend,
            stats: _metricsFor(metal),
            selected: metal == selected,
            onTap: () => onMetalChanged(metal),
          ),
          if (metal != MetalType.values.last)
            const SizedBox(height: AyarSpacing.md),
        ],
      ],
    );
  }

  List<StatsItem> _metricsFor(MetalType metal) {
    final data = _metalData[metal]!;
    if (metal == MetalType.gold) return data.stats;
    return [
      StatsItem(title: data.buyQuote.label, value: data.buyQuote.value),
      StatsItem(title: data.sellQuote.label, value: data.sellQuote.value),
    ];
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int index = 0; index < 2; index++) ...[
          Row(
            children: [
              AyarShimmer.box(
                width: 118,
                height: index == 0 ? 92 : 82,
                radius: BorderRadius.circular(AyarRadii.lg),
              ),
              const SizedBox(width: AyarSpacing.lg),
              Expanded(child: AyarShimmer.box(height: index == 0 ? 92 : 82)),
            ],
          ),
          if (index == 0) const SizedBox(height: AyarSpacing.md),
        ],
      ],
    );
  }
}

class _MetalOverviewTile extends StatelessWidget {
  const _MetalOverviewTile({
    required this.metal,
    required this.trend,
    required this.stats,
    required this.selected,
    required this.onTap,
  });

  final MetalType metal;
  final PriceTrend trend;
  final List<StatsItem> stats;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isGold = metal == MetalType.gold;
    final Color badgeColor =
        isGold ? const Color(0xFFF6E3A4) : const Color(0xFFD6D3E5);
    final Color badgeTextColor =
        isGold ? AyarTheme.charcoal : AyarTheme.charcoal.withOpacity(0.85);
    final Color indicatorColor =
        trend.isPositive ? AyarTheme.success : AyarTheme.danger;
    final double tileHeight = stats.length >= 4 ? 92 : 84;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: tileHeight,
            width: 118,
            padding: const EdgeInsets.symmetric(
              horizontal: AyarSpacing.md,
              vertical: AyarSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(AyarRadii.lg),
              border: Border.all(
                color:
                    selected
                        ? Colors.white.withOpacity(0.35)
                        : Colors.transparent,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  metal.label,
                  style: AyarTheme.title.copyWith(
                    fontSize: 17,
                    color: badgeTextColor,
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(isGold ? 0.45 : 0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(trend.icon, color: indicatorColor, size: 26),
                ),
              ],
            ),
          ),
          const SizedBox(width: AyarSpacing.lg),
          Expanded(
            child: SizedBox(
              height: tileHeight,
              child: StatsRow(
                items: stats,
                highlight: selected,
                compact: stats.length >= 4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuySellSkeleton extends StatelessWidget {
  const _BuySellSkeleton();

  @override
  Widget build(BuildContext context) {
    return AyarShimmer.box(height: AyarSizes.buySellCardHeight);
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton();

  @override
  Widget build(BuildContext context) {
    return AyarShimmer.box(height: AyarSizes.chartSkeletonHeight);
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.selectedRange,
    required this.onRangeChanged,
    required this.points,
  });

  final ChartRange selectedRange;
  final ValueChanged<ChartRange> onRangeChanged;
  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AyarSpacing.lg),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(color: AyarTheme.outline.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedPills(
            values: ChartRange.values.map((range) => range.label).toList(),
            selected: selectedRange.index,
            onChanged: (index) => onRangeChanged(ChartRange.values[index]),
          ),
          const SizedBox(height: AyarSpacing.lg),
          RepaintBoundary(
            child: SizedBox(
              height: AyarSizes.chartVisualHeight,
              child: AyarLineChart(
                key: ValueKey('${selectedRange.name}-${points.length}'),
                points: points,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AyarSpacing.lg,
        vertical: AyarSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AyarTheme.danger.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(color: AyarTheme.danger.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AyarTheme.danger),
          const SizedBox(width: AyarSpacing.sm),
          Expanded(
            child: Text(
              'Unable to refresh prices. Please try again.',
              style: AyarTheme.body.copyWith(color: AyarTheme.danger),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

enum MetalType { gold, silver }

extension on MetalType {
  String get label => this == MetalType.gold ? 'Gold' : 'Silver';
}

enum ChartRange { tenMinutes, oneHour, sixHours, twelveHours, oneDay }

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
    }
  }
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
    required this.icon,
    required this.iconColor,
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
  final IconData icon;
  final Color iconColor;
}

class MetalDashboardData {
  const MetalDashboardData({
    required this.spot,
    required this.stats,
    required this.buyQuote,
    required this.sellQuote,
    required this.chartSeries,
    required this.weightItems,
    required this.railTrend,
  });

  final SpotInfo spot;
  final List<StatsItem> stats;
  final QuoteValue buyQuote;
  final QuoteValue sellQuote;
  final Map<ChartRange, List<ChartPoint>> chartSeries;
  final List<WeightItem> weightItems;
  final PriceTrend railTrend;
}

const _goldWeights = [
  WeightItem(label: '1 gm', brand: 'Valcambi Suisse', price: '43.550 KD'),
  WeightItem(label: '2.5 gm', brand: 'Valcambi Suisse', price: '92.200 KD'),
  WeightItem(label: '5 gm', brand: 'Valcambi Suisse', price: '183.650 KD'),
  WeightItem(label: '10 gm', brand: 'Valcambi Suisse', price: '362.100 KD'),
  WeightItem(label: '15.55 gm', brand: 'Valcambi Suisse', price: '558.900 KD'),
  WeightItem(label: '20 gm', brand: 'Valcambi Suisse', price: '723.100 KD'),
  WeightItem(label: '31.1 gm', brand: 'Valcambi Suisse', price: '1,093.750 KD'),
  WeightItem(label: '50 gm', brand: 'Valcambi Suisse', price: '1,752.200 KD'),
  WeightItem(label: '100 gm', brand: 'Valcambi Suisse', price: '3,503.100 KD'),
  WeightItem(label: '250 gm', brand: 'Valcambi Suisse', price: '8,757.900 KD'),
];

const _silverWeights = [
  WeightItem(label: '1 gm', brand: 'Argor Heraeus', price: '12.150 KD'),
  WeightItem(label: '2.5 gm', brand: 'Argor Heraeus', price: '25.400 KD'),
  WeightItem(label: '5 gm', brand: 'Argor Heraeus', price: '48.730 KD'),
  WeightItem(label: '10 gm', brand: 'Argor Heraeus', price: '91.120 KD'),
  WeightItem(label: '15.55 gm', brand: 'Argor Heraeus', price: '133.900 KD'),
  WeightItem(label: '20 gm', brand: 'Argor Heraeus', price: '177.250 KD'),
  WeightItem(label: '31.1 gm', brand: 'Argor Heraeus', price: '266.580 KD'),
  WeightItem(label: '50 gm', brand: 'Argor Heraeus', price: '421.800 KD'),
  WeightItem(label: '100 gm', brand: 'Argor Heraeus', price: '835.420 KD'),
  WeightItem(label: '250 gm', brand: 'Argor Heraeus', price: '2,070.300 KD'),
];

final Map<MetalType, MetalDashboardData> _metalData = {
  MetalType.gold: MetalDashboardData(
    spot: SpotInfo(
      title: 'Gold Spot / U.S. Dollar',
      ticker: 'XAUUSD',
      vendor: 'OANDA',
      price: 4120.080,
      currency: 'USD',
      deltaValue: -5.995,
      deltaPercent: -0.15,
      trend: PriceTrend.down,
      timestamp: 'As of today at 18:20 GMT+3',
      icon: Icons.auto_graph_rounded,
      iconColor: AyarTheme.gold,
    ),
    stats: const [
      StatsItem(title: '24K', value: '41.850 KD'),
      StatsItem(title: '22K', value: '38.150 KD'),
      StatsItem(title: '21K', value: '36.450 KD'),
      StatsItem(title: '18K', value: '31.450 KD'),
    ],
    buyQuote: const QuoteValue(label: 'Buy Price', value: '41.850 KD'),
    sellQuote: const QuoteValue(label: 'Sell Price', value: '41.150 KD'),
    chartSeries: {
      ChartRange.tenMinutes: _goldSeriesTenMinutes,
      ChartRange.oneHour: _goldSeriesOneHour,
      ChartRange.sixHours: _goldSeriesSixHours,
      ChartRange.twelveHours: _goldSeriesTwelveHours,
      ChartRange.oneDay: _goldSeriesOneDay,
    },
    weightItems: _goldWeights,
    railTrend: PriceTrend.up,
  ),
  MetalType.silver: MetalDashboardData(
    spot: SpotInfo(
      title: 'Silver / U.S. Dollar',
      ticker: 'XAGUSD',
      vendor: 'OANDA',
      price: 48.75730,
      currency: 'USD',
      deltaValue: -0.16065,
      deltaPercent: -0.33,
      trend: PriceTrend.down,
      timestamp: 'As of today at 18:21 GMT+3',
      icon: Icons.diamond_outlined,
      iconColor: AyarTheme.textSecondary,
    ),
    stats: const [
      StatsItem(title: '24K', value: '3.150 KD'),
      StatsItem(title: '22K', value: '2.850 KD'),
      StatsItem(title: '21K', value: '2.720 KD'),
      StatsItem(title: '18K', value: '2.210 KD'),
    ],
    buyQuote: const QuoteValue(label: 'Buy Price', value: '3.150 KD'),
    sellQuote: const QuoteValue(label: 'Sell Price', value: '3.050 KD'),
    chartSeries: {
      ChartRange.tenMinutes: _silverSeriesTenMinutes,
      ChartRange.oneHour: _silverSeriesOneHour,
      ChartRange.sixHours: _silverSeriesSixHours,
      ChartRange.twelveHours: _silverSeriesTwelveHours,
      ChartRange.oneDay: _silverSeriesOneDay,
    },
    weightItems: _silverWeights,
    railTrend: PriceTrend.down,
  ),
};

const _goldSeriesTenMinutes = [
  ChartPoint('7:10 PM', 41.820),
  ChartPoint('7:20 PM', 41.900),
  ChartPoint('7:30 PM', 41.840),
  ChartPoint('7:40 PM', 41.870),
  ChartPoint('7:50 PM', 41.950),
  ChartPoint('8:00 PM', 42.080),
];

const _goldSeriesOneHour = [
  ChartPoint('7:00 PM', 41.720),
  ChartPoint('7:15 PM', 41.790),
  ChartPoint('7:30 PM', 41.810),
  ChartPoint('7:45 PM', 41.760),
  ChartPoint('8:00 PM', 41.880),
  ChartPoint('8:15 PM', 41.950),
  ChartPoint('8:30 PM', 42.050),
];

const _goldSeriesSixHours = [
  ChartPoint('2 PM', 41.500),
  ChartPoint('3 PM', 41.620),
  ChartPoint('4 PM', 41.560),
  ChartPoint('5 PM', 41.600),
  ChartPoint('6 PM', 41.720),
  ChartPoint('7 PM', 41.680),
  ChartPoint('8 PM', 41.950),
];

const _goldSeriesTwelveHours = [
  ChartPoint('8 AM', 41.200),
  ChartPoint('10 AM', 41.420),
  ChartPoint('12 PM', 41.380),
  ChartPoint('2 PM', 41.560),
  ChartPoint('4 PM', 41.480),
  ChartPoint('6 PM', 41.720),
  ChartPoint('8 PM', 41.950),
];

const _goldSeriesOneDay = [
  ChartPoint('Mon', 40.950),
  ChartPoint('Tue', 41.120),
  ChartPoint('Wed', 40.980),
  ChartPoint('Thu', 41.350),
  ChartPoint('Fri', 41.620),
  ChartPoint('Sat', 41.430),
  ChartPoint('Sun', 41.950),
];

const _silverSeriesTenMinutes = [
  ChartPoint('7:10 PM', 47.950),
  ChartPoint('7:20 PM', 47.870),
  ChartPoint('7:30 PM', 47.920),
  ChartPoint('7:40 PM', 47.860),
  ChartPoint('7:50 PM', 47.910),
  ChartPoint('8:00 PM', 48.120),
];

const _silverSeriesOneHour = [
  ChartPoint('7:00 PM', 47.650),
  ChartPoint('7:15 PM', 47.720),
  ChartPoint('7:30 PM', 47.680),
  ChartPoint('7:45 PM', 47.730),
  ChartPoint('8:00 PM', 47.840),
  ChartPoint('8:15 PM', 47.900),
  ChartPoint('8:30 PM', 48.050),
];

const _silverSeriesSixHours = [
  ChartPoint('2 PM', 47.300),
  ChartPoint('3 PM', 47.180),
  ChartPoint('4 PM', 47.240),
  ChartPoint('5 PM', 47.280),
  ChartPoint('6 PM', 47.360),
  ChartPoint('7 PM', 47.410),
  ChartPoint('8 PM', 48.050),
];

const _silverSeriesTwelveHours = [
  ChartPoint('8 AM', 46.900),
  ChartPoint('10 AM', 47.120),
  ChartPoint('12 PM', 47.060),
  ChartPoint('2 PM', 47.180),
  ChartPoint('4 PM', 47.210),
  ChartPoint('6 PM', 47.430),
  ChartPoint('8 PM', 48.050),
];

const _silverSeriesOneDay = [
  ChartPoint('Mon', 46.450),
  ChartPoint('Tue', 46.720),
  ChartPoint('Wed', 46.630),
  ChartPoint('Thu', 46.950),
  ChartPoint('Fri', 47.180),
  ChartPoint('Sat', 47.020),
  ChartPoint('Sun', 48.050),
];
