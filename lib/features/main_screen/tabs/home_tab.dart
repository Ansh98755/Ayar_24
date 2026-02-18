import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/home/controller/metal_price_controller.dart';
import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/features/home/providers/home_providers.dart';
import 'package:ayar_app/features/home/view/widgets/metal_ticker_widgets.dart';
import 'package:ayar_app/features/home/view/widgets/quick_buy_category_card.dart';
import 'package:ayar_app/features/home/view/widgets/trading_view_quote_widget.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_line_chart.dart';
import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/widgets/cart_error_snack.dart';
import 'package:ayar_app/widgets/segmented_pills.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  @override
  Widget build(BuildContext context) {
    ref.listen<CartController>(cartControllerProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null &&
          message != previous?.errorMessage &&
          context.mounted) {
        showCartErrorSnackBar(context, message);
      }
    });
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
          onCartTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
          onGoldTap: () => GoldGptBottomSheet.show(context),
          countdownSeconds: metalState.secondsLeft,
        ),
        Expanded(
          child: CustomScrollView(
            key: const PageStorageKey('home-tab'),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      10.w, // Responsive padding based on Figma design (440x956)
                  vertical: AyarSpacing.xs.h,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      if (!hasCoreData)
                        const Expanded(child: _QuoteCardSkeleton())
                      else ...[
                        Expanded(
                          child: TradingViewQuoteWidget(
                            data: goldData!,
                            metal: MetalType.gold,
                          ),
                        ),
                        SizedBox(width: AyarSpacing.sm),
                        Expanded(
                          child: TradingViewQuoteWidget(
                            data: silverData!,
                            metal: MetalType.silver,
                          ),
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
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal:
                                  10.w, // Responsive padding based on Figma design
                              vertical: AyarSpacing.sm.h,
                            ),
                            child: _ErrorBanner(
                              message: error,
                              onRetry:
                                  () =>
                                      ref
                                          .read(
                                            metalPriceControllerProvider
                                                .notifier,
                                          )
                                          .refresh(),
                            ),
                          )
                          : const SizedBox.shrink(),
                ),
              ),
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  10.w, // Responsive padding based on Figma design (440x956)
                  AyarSpacing.md.h,
                  10.w,
                  AyarSpacing.sm.h,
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
                padding: EdgeInsetsDirectional.fromSTEB(
                  10.w, // Responsive padding based on Figma design (440x956)
                  AyarSpacing.md.h,
                  10.w,
                  AyarSpacing.lg.h,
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
                                      .read(
                                        metalPriceControllerProvider.notifier,
                                      )
                                      .setChartSelection(selectedMetal, range),
                              points: chartPoints,
                            ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  10.w, // Responsive padding based on Figma design (440x956)
                  AyarSpacing.md.h,
                  10.w,
                  AyarSpacing.xl.h,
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
                          (_, __) => const SliverToBoxAdapter(
                            child: SizedBox.shrink(),
                          ),
                      data: (items) {
                        if (items.isEmpty) {
                          return const SliverToBoxAdapter(
                            child: SizedBox.shrink(),
                          );
                        }
                        return SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AyarSpacing.md,
                                crossAxisSpacing: AyarSpacing.md,
                                childAspectRatio: 0.9,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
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
                  height:
                      mediaQuery.viewPadding.bottom + AyarSizes.bottomSpacer,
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
        AyarShimmer.box(
          height: 60.h,
          radius: BorderRadius.circular(12.r),
        ), // Responsive based on Figma design
        SizedBox(height: AyarSpacing.md.h),
        AyarShimmer.box(
          height: 60.h,
          radius: BorderRadius.circular(12.r),
        ), // Responsive based on Figma design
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
        Expanded(
          child: AyarShimmer.box(
            width: double.infinity,
            height: 116.h, // Responsive height based on Figma design
            radius: BorderRadius.circular(18.r), // Responsive radius
          ),
        ),
        SizedBox(width: AyarSpacing.sm.w),
        Expanded(
          child: AyarShimmer.box(
            width: double.infinity,
            height: 116.h, // Responsive height based on Figma design
            radius: BorderRadius.circular(18.r), // Responsive radius
          ),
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
    final minY = _minY(spots);
    return Container(
      padding: EdgeInsets.only(
        left: AyarSpacing.sm.w, // Reduced left padding to stretch graph
        right: AyarSpacing.lg.w,
        top: AyarSpacing.lg.w,
        bottom: AyarSpacing.lg.w,
      ), // Responsive padding based on Figma design
      decoration: BoxDecoration(
        color: const Color(0xFF353535),
        borderRadius: BorderRadius.circular(14.r), // Responsive radius
        border: Border.all(color: AyarTheme.outline.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 28.r, // Responsive blur radius
            offset: Offset(0, 16.h), // Responsive offset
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
                    fontSize: 12.sp,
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
          SizedBox(height: AyarSpacing.lg.h), // Responsive spacing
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
                        strokeWidth: 1.w, // Responsive stroke width
                      ),
                  getDrawingVerticalLine:
                      (_) => FlLine(
                        color: AyarTheme.outline.withOpacity(0.18),
                        strokeWidth: 1.w, // Responsive stroke width
                      ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.7),
                      width: 2.w,
                    ), // Only show positive X-axis (bottom)
                    left: BorderSide(
                      color: Colors.white.withOpacity(0.7),
                      width: 2.w,
                    ), // Only show positive Y-axis (left)
                    top: BorderSide.none, // Hide top axis
                    right: BorderSide.none, // Hide right axis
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
                      reservedSize:
                          60.h, // Increased to accommodate rotated text
                      interval: (spots.length / 4).clamp(1, 6).toDouble(),
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length)
                          return const SizedBox.shrink();
                        // Hide the first label (at origin) to prevent overlap with Y-axis
                        if (idx == 0) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Transform.rotate(
                            angle:
                                -0.785, // Rotate -45 degrees for better visibility
                            alignment: Alignment.center,
                            child: Text(
                              points[idx].label,
                              style: AyarTheme.hint.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize:
                          50.w, // Reduced from 80.w to stretch graph and use more width
                      interval: _yInterval(spots),
                      getTitlesWidget: (value, _) {
                        final maxY = _maxY(spots);
                        // Hide the bottom-most label (at origin) to prevent overlap with X-axis
                        if ((value - minY).abs() < 0.001) {
                          return const SizedBox.shrink();
                        }
                        // Hide the top-most label if it's too close to maxY to prevent overlap
                        if ((value - maxY).abs() < 0.001) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          '${value.toStringAsFixed(3)}\nKD',
                          style: AyarTheme.hint.copyWith(
                            fontSize: 16.sp,
                            height:
                                0.9, // Compact line height for minimal spacing
                          ),
                          textAlign: TextAlign.center,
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
                    barWidth: 2.4.w, // Responsive bar width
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
                            radius: 3.w, // Responsive dot radius
                            color: AyarTheme.gold,
                            strokeColor: Colors.white,
                            strokeWidth: 1.w, // Responsive stroke width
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
    // Use range / 3 instead of range / 4 to reduce number of labels and prevent overlap
    // This will show approximately 4 labels (min, and 3 intervals) instead of 5
    return range / 3;
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal:
            AyarSpacing.lg.w, // Responsive padding based on Figma design
        vertical: AyarSpacing.md.h,
      ),
      decoration: BoxDecoration(
        color: AyarTheme.danger.withOpacity(0.15),
        borderRadius: BorderRadius.circular(
          AyarRadii.lg.r,
        ), // Responsive radius
        border: Border.all(
          color: AyarTheme.danger.withOpacity(0.5),
          width: 1.5.w, // Responsive border width
        ),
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
