import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/home/controller/metal_price_controller.dart';
import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/features/home/providers/home_providers.dart';
import 'package:ayar_app/features/home/view/widgets/metal_ticker_widgets.dart';
import 'package:ayar_app/features/home/view/widgets/quick_buy_category_card.dart';
import 'package:ayar_app/features/home/view/widgets/trading_view_quote_widget.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_line_chart.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/segmented_pills.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(cartControllerProvider).ensureLoaded();
    });
  }

  void _onRefresh() {
    ref.read(metalPriceControllerProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CartController>(
      cartControllerProvider,
      (previous, next) {
        final message = next.errorMessage;
        if (message != null && message != previous?.errorMessage) {
          showApiErrorDialog(context, message: message);
        }
      },
    );
    final mediaQuery = MediaQuery.of(context);
    final metalState = ref.watch(metalPriceControllerProvider);
    final data = metalState.data;
    final selectedMetal = metalState.currentChartMetal;
    final selectedRange = metalState.currentChartRange;
    final selectedData = data[selectedMetal];
    final goldData = data[MetalType.gold];
    final silverData = data[MetalType.silver];
    final hasCoreData =
        selectedData != null && goldData != null && silverData != null;
    final isInitialLoading = !hasCoreData;
    final error = metalState.error;
    final chartPoints =
        selectedData?.chartSeries[selectedRange] ??
        (selectedData?.chartSeries.isNotEmpty == true
            ? selectedData!.chartSeries.values.first
            : null);

    return Column(
      children: [
        MainScreenAppBar(
          onRefresh: _onRefresh,
          onBellTap: () => NotificationLauncher.open(context),
          onGoldTap: () => GoldGptBottomSheet.show(context),
          countdownSeconds: metalState.secondsLeft,
        ),
        Expanded(
          child: CustomScrollView(
            key: const PageStorageKey('home-tab'),
            slivers: [
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AyarSpacing.lg,
                    vertical: AyarSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      if (!hasCoreData)
                        const _QuoteCardSkeleton()
                      else ...[
                        TradingViewQuoteWidget(
                          data: goldData!,
                          metal: MetalType.gold,
                        ),
                        const SizedBox(width: AyarSpacing.sm),
                        TradingViewQuoteWidget(
                          data: silverData!,
                          metal: MetalType.silver,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: AyarDurations.fast,
                  child:
                      error != null
                          ? Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AyarSpacing.lg,
                              vertical: AyarSpacing.sm,
                            ),
                            child: _ErrorBanner(
                              message: error,
                              onRetry: _onRefresh,
                            ),
                          )
                          : const SizedBox.shrink(),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AyarSpacing.lg,
                  AyarSpacing.md,
                  AyarSpacing.lg,
                  AyarSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child:
                      isInitialLoading
                          ? const _DualCardSkeleton()
                          : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              GoldTickerRow(data: goldData!),
                              const SizedBox(height: AyarSpacing.md),
                              SilverTickerRow(data: silverData!),
                            ],
                          ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AyarSpacing.lg,
                  AyarSpacing.md,
                  AyarSpacing.lg,
                  AyarSpacing.lg,
                ),
                sliver: SliverToBoxAdapter(
                  child: AnimatedSwitcher(
                    duration: AyarDurations.fast,
                    child:
                        isInitialLoading ||
                                chartPoints == null ||
                                chartPoints.length < 2
                            ? const _ChartSkeleton()
                            : _ChartCard(
                              selectedRange: selectedRange,
                              onRangeChanged:
                                  (range) => ref
                                      .read(metalPriceControllerProvider.notifier)
                                      .setChartSelection(selectedMetal, range),
                              points: chartPoints,
                            ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AyarSpacing.lg,
                  AyarSpacing.md,
                  AyarSpacing.lg,
                  AyarSpacing.xl,
                ),
                sliver: Consumer(
                  builder: (context, ref, _) {
                    final quickBuyAsync = ref.watch(quickBuyItemsProvider);
                    return quickBuyAsync.when(
                      loading:
                          () => const SliverToBoxAdapter(
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AyarTheme.gold,
                              ),
                            ),
                          ),
                      error:
                          (_, __) =>
                              const SliverToBoxAdapter(child: SizedBox.shrink()),
                      data: (items) {
                        if (items.isEmpty) {
                          return const SliverToBoxAdapter(child: SizedBox.shrink());
                        }
                        return SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AyarSpacing.md,
                                crossAxisSpacing: AyarSpacing.md,
                                childAspectRatio: 0.9,
                              ),
                          delegate: SliverChildBuilderDelegate((context, index) {
                            final item = items[index];
                            return QuickBuyCategoryCard(item: item);
                          }, childCount: items.length),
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
          ),
        ),
      ],
    );
  }
}

class _DualCardSkeleton extends StatelessWidget {
  const _DualCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AyarShimmer.box(height: 60, radius: BorderRadius.circular(12)),
        const SizedBox(height: AyarSpacing.md),
        AyarShimmer.box(height: 60, radius: BorderRadius.circular(12)),
      ],
    );
  }
}

class _QuoteCardSkeleton extends StatelessWidget {
  const _QuoteCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AyarShimmer.box(
          width: 340,
          height: 116,
          radius: BorderRadius.circular(18),
        ),
        const SizedBox(width: AyarSpacing.sm),
        AyarShimmer.box(
          width: 340,
          height: 116,
          radius: BorderRadius.circular(18),
        ),
      ],
    );
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton();

  @override
  Widget build(BuildContext context) {
    return AyarShimmer.box(height: AyarSizes.chartVisualHeight + 80);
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
    final spots = _toSpots(points);
    return Container(
      padding: const EdgeInsets.all(AyarSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFF353535),
        borderRadius: BorderRadius.circular(14),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Per Gram Price',
                  overflow: TextOverflow.ellipsis,
                  style: AyarTheme.hint.copyWith(
                    color: AyarTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              SegmentedPills(
                values: ChartRange.values.map((range) => range.label).toList(),
                selected: selectedRange.index,
                onChanged: (index) => onRangeChanged(ChartRange.values[index]),
              ),
            ],
          ),
          const SizedBox(height: AyarSpacing.lg),
          SizedBox(
            height: AyarSizes.chartVisualHeight,
            child: LineChart(
              LineChartData(
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: AyarTheme.charcoal.withOpacity(0.9),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final label = points[spot.x.toInt()].label;
                        return LineTooltipItem(
                          '$label\n${spot.y.toStringAsFixed(3)} KD',
                          AyarTheme.body.copyWith(color: AyarTheme.gold),
                        );
                      }).toList();
                    },
                  ),
                ),
                minY: _minY(spots),
                maxY: _maxY(spots),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine:
                      (_) => FlLine(
                        color: AyarTheme.outline.withOpacity(0.25),
                        strokeWidth: 1,
                      ),
                  getDrawingVerticalLine:
                      (_) => FlLine(
                        color: AyarTheme.outline.withOpacity(0.18),
                        strokeWidth: 1,
                      ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: AyarTheme.outline.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: (spots.length / 4).clamp(1, 6).toDouble(),
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length)
                          return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            points[idx].label,
                            style: AyarTheme.hint.copyWith(fontSize: 10),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 54,
                      interval: _yInterval(spots),
                      getTitlesWidget: (value, _) {
                        return Text(
                          '${value.toStringAsFixed(3)} KD',
                          style: AyarTheme.hint.copyWith(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: AyarTheme.gold,
                    barWidth: 2.4,
                    curveSmoothness: 0.18,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AyarTheme.gold.withOpacity(0.28),
                          AyarTheme.gold.withOpacity(0.04),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter:
                          (_, __, ___, ____) => FlDotCirclePainter(
                            radius: 3,
                            color: AyarTheme.gold,
                            strokeColor: Colors.white,
                            strokeWidth: 1,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _toSpots(List<ChartPoint> points) {
    return List<FlSpot>.generate(
      points.length,
      (index) => FlSpot(index.toDouble(), points[index].value),
    );
  }

  double _minY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    final minVal = spots.map((e) => e.y).reduce((a, b) => a < b ? a : b);
    return (minVal - 0.05).clamp(0, double.infinity);
  }

  double _maxY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    final maxVal = spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    return maxVal + 0.05;
  }

  double _yInterval(List<FlSpot> spots) {
    if (spots.length < 2) return 0.05;
    final minVal = _minY(spots);
    final maxVal = _maxY(spots);
    final range = (maxVal - minVal).clamp(0.05, double.infinity);
    return range / 4;
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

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
              message ?? 'Unable to refresh prices. Please try again.',
              style: AyarTheme.body.copyWith(color: AyarTheme.danger),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
