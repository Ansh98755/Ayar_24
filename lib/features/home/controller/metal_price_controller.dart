import 'dart:async';

import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/features/home/repository/metal_price_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/theme/ayar_tokens.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_line_chart.dart';
import 'package:ayar_app/widgets/buy_sell_card.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:ayar_app/widgets/stats_row.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MetalPriceState {
  const MetalPriceState({
    required this.data,
    this.loadingLatest = true,
    this.loadingHistory = false,
    this.error,
    this.secondsLeft = AyarSizes.refreshCountdownSecs,
    this.currentChartMetal = MetalType.gold,
    this.currentChartRange = ChartRange.tenMinutes,
  });

  final Map<MetalType, MetalDashboardData> data;
  final bool loadingLatest;
  final bool loadingHistory;
  final String? error;
  final int secondsLeft;
  final MetalType currentChartMetal;
  final ChartRange currentChartRange;

  MetalPriceState copyWith({
    Map<MetalType, MetalDashboardData>? data,
    bool? loadingLatest,
    bool? loadingHistory,
    String? error,
    int? secondsLeft,
    MetalType? currentChartMetal,
    ChartRange? currentChartRange,
    bool clearError = false,
  }) {
    return MetalPriceState(
      data: data ?? this.data,
      loadingLatest: loadingLatest ?? this.loadingLatest,
      loadingHistory: loadingHistory ?? this.loadingHistory,
      error: clearError ? null : (error ?? this.error),
      secondsLeft: secondsLeft ?? this.secondsLeft,
      currentChartMetal: currentChartMetal ?? this.currentChartMetal,
      currentChartRange: currentChartRange ?? this.currentChartRange,
    );
  }
}

class MetalPriceNotifier extends StateNotifier<MetalPriceState> {
  MetalPriceNotifier(this._ref)
    : _repo = _ref.read(metalPriceRepositoryProvider),
      super(const MetalPriceState(data: {})) {
    _init();
  }

  final Ref _ref;
  final MetalPriceRepository _repo;

  final Map<MetalType, List<MetalPriceEntry>> _latest = {};
  final Map<MetalType, Map<ChartRange, List<ChartPoint>>> _history = {};

  Timer? _countdown;
  bool _refreshing = false;

  Future<void> _init() async {
    _startCountdown();
    await refresh(manual: false);
  }

  void _startCountdown() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_refreshing) return;
      final next = state.secondsLeft - 1;
      if (next <= 0) {
        refresh(suppressLogs: true);
      } else {
        state = state.copyWith(secondsLeft: next);
      }
    });
    _ref.onDispose(() {
      _countdown?.cancel();
    });
  }

  Future<void> refresh({
    bool manual = true,
    bool suppressLogs = false,
  }) async {
    if (_refreshing) return;
    _refreshing = true;
    state = state.copyWith(
      loadingLatest: true,
      error: manual ? null : state.error,
      secondsLeft: AyarSizes.refreshCountdownSecs,
    );
    try {
      final latest = await _repo.getLatestMetalPrices(
        suppressLogs: suppressLogs,
      );
      _latest
        ..[MetalType.gold] = latest.gold
        ..[MetalType.silver] = latest.silver;
      _rebuildDashboards();
      await _fetchHistory(
        metal: state.currentChartMetal,
        range: state.currentChartRange,
        silent: true,
        suppressLogs: suppressLogs,
      );
      state = state.copyWith(loadingLatest: false, clearError: true);
    } catch (error) {
      state = state.copyWith(loadingLatest: false, error: '$error');
    } finally {
      _refreshing = false;
    }
  }

  Future<void> setChartSelection(MetalType metal, ChartRange range) async {
    state = state.copyWith(currentChartMetal: metal, currentChartRange: range);
    await _fetchHistory(metal: metal, range: range);
  }

  Future<void> _fetchHistory({
    required MetalType metal,
    required ChartRange range,
    bool silent = false,
    bool suppressLogs = false,
  }) async {
    if (!silent) {
      state = state.copyWith(loadingHistory: true);
    }
    try {
      final history = await _repo.getMetalPriceHistory(
        metal: metal,
        range: range,
        suppressLogs: suppressLogs,
      );
      final chartPoints = _toChartPoints(history, range);
      final existing = Map<ChartRange, List<ChartPoint>>.from(
        _history[metal] ?? {},
      );
      existing[range] = chartPoints;
      _history[metal] = existing;
      _rebuildDashboards();
      state = state.copyWith(loadingHistory: false, clearError: true);
    } catch (error) {
      state = state.copyWith(loadingHistory: false, error: '$error');
    }
  }

  void _rebuildDashboards() {
    final previous = state.data;
    final Map<MetalType, MetalDashboardData> next = {};

    for (final metal in MetalType.values) {
      final entries = _latest[metal];
      if (entries == null || entries.isEmpty) continue;
      final double prevSpot =
          (previous[metal]?.spot.price ?? entries.first.numericValue)
              .toDouble();
      final spotEntry = entries.first;
      final spotPrice = spotEntry.numericValue;
      final delta = spotPrice - prevSpot;
      final double deltaPercent =
          prevSpot == 0 ? 0.0 : (delta / prevSpot) * 100;
      final trend =
          delta == 0
              ? (spotEntry.hasPriceIncreased ? PriceTrend.up : PriceTrend.down)
              : (delta > 0 ? PriceTrend.up : PriceTrend.down);

      final stats = entries.take(4).map(_toStatItem).toList(growable: false);
      final buyQuote = _quoteFromEntries(
        entries,
        isSell: false,
        fallback: spotPrice,
      );
      final sellQuote = _quoteFromEntries(
        entries,
        isSell: true,
        fallback: spotPrice,
      );

      final chartSeries = Map<ChartRange, List<ChartPoint>>.from(
        _history[metal] ?? {},
      );
      if (chartSeries.isEmpty) {
        chartSeries[state.currentChartRange] = _flatSeries(spotPrice);
      }

      final now = DateTime.now();
      final timestamp =
          'Updated at ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final spot = SpotInfo(
        title: metal.spotTitle,
        ticker: metal.ticker,
        vendor: 'Ayar',
        price: spotPrice,
        currency: 'KD',
        deltaValue: delta,
        deltaPercent: deltaPercent,
        trend: trend,
        timestamp: timestamp,
        icon:
            metal == MetalType.gold
                ? Icons.auto_graph_rounded
                : Icons.diamond_outlined,
        iconColor:
            metal == MetalType.gold ? AyarTheme.gold : AyarTheme.textSecondary,
      );

      next[metal] = MetalDashboardData(
        spot: spot,
        stats: stats.isEmpty ? [StatsItem(title: '-', value: '-')] : stats,
        buyQuote: buyQuote,
        sellQuote: sellQuote,
        chartSeries: chartSeries,
        railTrend: trend,
      );
    }

    state = state.copyWith(data: next);
  }

  StatsItem _toStatItem(MetalPriceEntry entry) => StatsItem(
    title: _formatPurity(entry.purityType),
    value: _formatValue(entry.numericValue),
  );

  String _formatPurity(String purity) {
    final lower = purity.toLowerCase();
    if (lower.contains('purchase')) return 'Buy Price';
    if (lower.contains('sell')) return 'Sell Price';
    return purity;
  }

  String _formatValue(double value) => '${value.toStringAsFixed(3)} KD';

  QuoteValue _quoteFromEntries(
    List<MetalPriceEntry> entries, {
    required bool isSell,
    required double fallback,
  }) {
    MetalPriceEntry? match;
    for (final entry in entries) {
      final lower = entry.purityType.toLowerCase();
      if (!isSell && lower.contains('purchase')) {
        match = entry;
        break;
      }
      if (isSell && lower.contains('sell')) {
        match = entry;
        break;
      }
    }
    match ??=
        isSell && entries.length > 1
            ? entries[1]
            : entries.isNotEmpty
            ? entries.first
            : null;
    final label = isSell ? 'Sell Price' : 'Buy Price';
    final value = match?.numericValue ?? fallback;
    return QuoteValue(label: label, value: _formatValue(value));
  }

  List<ChartPoint> _toChartPoints(
    List<MetalHistoryPoint> history,
    ChartRange range,
  ) {
    if (history.isEmpty) {
      return _flatSeries(0);
    }
    history.sort((a, b) => a.time.compareTo(b.time));
    final points = history
        .map(
          (point) => ChartPoint(_formatLabel(point.time, range), point.value),
        )
        .toList(growable: false);
    if (points.length == 1) {
      points.add(points.first);
    }
    return points;
  }

  List<ChartPoint> _flatSeries(double value) => [
    ChartPoint('—', value),
    ChartPoint('—', value),
  ];

  String _formatLabel(DateTime time, ChartRange range) {
    switch (range) {
      case ChartRange.tenMinutes:
      case ChartRange.oneHour:
        return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      case ChartRange.sixHours:
        final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
        final suffix = time.hour >= 12 ? 'PM' : 'AM';
        return '$hour $suffix';
      case ChartRange.oneDay:
      case ChartRange.sevenDays:
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return days[(time.weekday - 1).clamp(0, 6)];
      case ChartRange.twelveHours:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }
}

final metalPriceControllerProvider =
    StateNotifierProvider<MetalPriceNotifier, MetalPriceState>(
      (ref) => MetalPriceNotifier(ref),
    );
