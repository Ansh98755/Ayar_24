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
      // Ensure countdown is reset and timer continues after refresh
      state = state.copyWith(secondsLeft: AyarSizes.refreshCountdownSecs);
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

      // For gold, show ALL karat-based entries (24K, 22K, 21K, 18K, etc.), exclude weight/gm entries
      List<MetalPriceEntry> filteredEntries;
      if (metal == MetalType.gold) {
        // Get ALL karat entries - no limit
        // API returns format like "Karat 24 (Gm)" - explicitly allow this format
        // SIMPLE APPROACH: include any entry that has "karat" + number, regardless of "(Gm)" suffix
        final karatEntries = entries.where((entry) {
          final lower = entry.purityType.toLowerCase().trim();
          
          // Exclude purchase/sell entries only
          if (lower.contains('purchase') || lower.contains('sell')) {
            return false;
          }
          
          // SIMPLE CHECK: Does it contain "karat" followed by a number?
          // This will match "Karat 24 (Gm)" format from API - the "(Gm)" suffix is ignored
          // Pattern: "karat" + optional whitespace + digits (e.g., "karat 24", "karat24", "Karat 24 (Gm)")
          // This matches the API response format: "Karat 24 (Gm)", "Karat 22 (Gm)", etc.
          final hasKaratPattern = RegExp(r'karat\s*\d+').hasMatch(lower);
          if (hasKaratPattern) {
            // Include all entries with "Karat XX" pattern, including "(Gm)" format
            // The "(Gm)" is just part of the API format and doesn't exclude the entry
            return true;
          }
          
          // Also check for standard "XXK" format (e.g., "24K", "22K", "21K", "18K")
          // Exclude "XXkg", "XXkm" - only match "XXk" where k is standalone karat marker
          if (RegExp(r'\d+\s*k(?!g|m|\w)').hasMatch(lower) || 
              RegExp(r'^\d+\s*k$').hasMatch(lower.trim())) {
            return true;
          }
          
          return false;
        }).toList();
        
        // Sort karat entries by karat value (descending: 24K, 22K, 21K, 18K, etc.)
        if (karatEntries.isNotEmpty) {
          karatEntries.sort((a, b) {
            final aKarat = _extractKaratValue(a.purityType);
            final bKarat = _extractKaratValue(b.purityType);
            return bKarat.compareTo(aKarat); // Descending order (highest first)
          });
        }
        
        // If we found karat entries, use ALL of them. Otherwise, use any entries that aren't purchase/sell/gm
        if (karatEntries.isNotEmpty) {
          filteredEntries = karatEntries;
        } else {
          // Fallback: get any entries that look like karat entries (including "(Gm)" format)
          filteredEntries = entries.where((entry) {
            final lower = entry.purityType.toLowerCase().trim();
            final hasKaratPattern = RegExp(r'karat\s*\d+|\d+\s*k').hasMatch(lower);
            if (!hasKaratPattern || lower.contains('purchase') || lower.contains('sell')) {
              return false;
            }
            // Allow "(gm)" format - it's part of API response
            if (lower.contains('(gm)') || lower.contains('(kg)') || lower.contains('(gm') || lower.contains('(kg')) {
              return true;
            }
            // Exclude standalone weight-related words
            return !RegExp(r'\bgm\b').hasMatch(lower) && 
                   !RegExp(r'\bgram\b').hasMatch(lower) &&
                   !RegExp(r'\bweight\b').hasMatch(lower) &&
                   !RegExp(r'\bbalance\b').hasMatch(lower) &&
                   !RegExp(r'\bavailable\b').hasMatch(lower);
          }).toList();
        }
      } else {
        // For silver, keep limit of 4
        filteredEntries = entries.take(4).toList();
      }
      
      // Convert to stats and ensure we have valid entries - NO LIMIT for gold, keep limit for silver
      final tempStats = filteredEntries.map(_toStatItem).where((stat) {
        // Filter out empty titles and ensure value is valid
        // IMPORTANT: Only filter truly empty/invalid values, not valid prices
        return stat.title.isNotEmpty && 
               stat.value.isNotEmpty && 
               stat.value.trim() != '0.000 KD' && // Only exclude actual zero values
               stat.title.trim() != '-';
      }).toList(growable: false);
      
      // If no valid stats found for gold, try less strict filtering
      List<StatsItem> finalStats;
      if (tempStats.isEmpty && metal == MetalType.gold) {
        // Try with less strict filtering - allow "(Gm)" format from API
        final lessFiltered = entries
            .where((entry) {
              final lower = entry.purityType.toLowerCase().trim();
              // Check for karat pattern (handles "Karat 24 (Gm)" format - already lowercased)
              final hasKaratPattern = RegExp(r'karat\s*\d+|\d+\s*k').hasMatch(lower);
              if (!hasKaratPattern || lower.contains('purchase') || lower.contains('sell')) {
                return false;
              }
              // Explicitly allow "(gm)" format - it's part of API response like "Karat 24 (Gm)"
              if (lower.contains('(gm)') || lower.contains('(kg)') || lower.contains('(gm') || lower.contains('(kg')) {
                return true;
              }
              // Exclude standalone weight-related words, but not when in parentheses
              return !RegExp(r'\bgm\b').hasMatch(lower) && 
                     !RegExp(r'\bgram\b').hasMatch(lower) &&
                     !RegExp(r'\bweight\b').hasMatch(lower) &&
                     !RegExp(r'\bbalance\b').hasMatch(lower) &&
                     !RegExp(r'\bavailable\b').hasMatch(lower);
            })
            .map((entry) => StatsItem(
                  title: _formatPurityFallback(entry.purityType),
                  value: _formatValue(entry.numericValue),
                ))
            .where((stat) => stat.title.isNotEmpty)
            .toList(growable: false);
        
        finalStats = lessFiltered.isEmpty 
            ? [StatsItem(title: '24K', value: _formatValue(spotPrice))] 
            : lessFiltered;
      } else {
        finalStats = tempStats;
      }
      
      final stats = finalStats;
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
        stats: stats.isNotEmpty ? stats : [StatsItem(title: '24K', value: _formatValue(spotPrice))],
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
    return _formatPurityFallback(purity);
  }
  
  String _formatPurityFallback(String purity) {
    if (purity.isEmpty) return '';
    
    final lower = purity.toLowerCase().trim();
    // Don't show purchase/sell labels in stats, only show karat labels
    if (lower.contains('purchase') || lower.contains('sell')) return '';
    
    // Extract karat value (e.g., "24K", "22K") from the purity string
    // Handle formats like:
    // - "Karat 24 (Gm)" -> "24K"
    // - "24K", "24 K", "24k"
    // - "Gold 24K", "24K Gold"
    // - "24 Karat", etc.
    
    // First try to match "Karat XX" or "Karat XX (Gm)" format (API response format)
    // Convert to lowercase for case-insensitive matching
    var match = RegExp(r'karat\s*(\d+)').firstMatch(lower);
    if (match != null) {
      return '${match.group(1)}K';
    }
    
    // Try standard patterns: "24K", "24 K", etc. - use lowercase for matching
    match = RegExp(r'(\d+)\s*k(?:arat)?\b').firstMatch(lower);
    if (match == null) {
      match = RegExp(r'\b(\d+)\s*k').firstMatch(lower);
    }
    if (match == null) {
      match = RegExp(r'(\d+)\s*k').firstMatch(lower);
    }
    
    if (match != null) {
      return '${match.group(1)}K';
    }
    
    // If it already looks like a karat value (e.g., "24K"), return it directly
    final trimmed = purity.trim();
    if (RegExp(r'^\d+k$').hasMatch(lower.trim())) {
      return trimmed.toUpperCase();
    }
    
    // If the string contains a number and 'k', try to extract it more aggressively
    if (lower.contains('k') && RegExp(r'\d').hasMatch(lower)) {
      final numberMatch = RegExp(r'(\d+)').firstMatch(lower);
      if (numberMatch != null) {
        final karat = numberMatch.group(1);
        // Only return if it's a reasonable karat value (e.g., 18-24)
        if (karat != null) {
          final karatNum = int.tryParse(karat);
          if (karatNum != null && karatNum >= 18 && karatNum <= 24) {
            return '${karat}K';
          }
        }
      }
    }
    
    // If no karat pattern found, return empty to filter it out
    return '';
  }

  String _formatValue(double value) {
    // Ensure value is formatted as price in KD, no units like "gm"
    return '${value.toStringAsFixed(3)} KD';
  }
  
  int _extractKaratValue(String purity) {
    // Extract numeric karat value for sorting (e.g., "Karat 24 (Gm)" -> 24, "24K" -> 24, "22K" -> 22)
    final lower = purity.toLowerCase().trim();
    // First try "Karat XX" format (API response format) - use lowercase for matching
    var match = RegExp(r'karat\s*(\d+)').firstMatch(lower);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '0') ?? 0;
    }
    
    // Try standard patterns: "24K", "24 K", etc. - use lowercase for matching
    match = RegExp(r'(\d+)\s*k').firstMatch(lower);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '0') ?? 0;
    }
    
    // Try alternative patterns - extract first number that's a valid karat value
    final numberMatch = RegExp(r'(\d+)').firstMatch(purity);
    if (numberMatch != null) {
      final karat = int.tryParse(numberMatch.group(1) ?? '0');
      if (karat != null && karat >= 18 && karat <= 24) {
        return karat;
      }
    }
    return 0; // Default for non-karat entries
  }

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
        final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
        final minute = time.minute.toString().padLeft(2, '0');
        final suffix = time.hour >= 12 ? 'PM' : 'AM';
        return '$hour12:$minute $suffix';
      case ChartRange.sixHours:
        final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
        final suffix = time.hour >= 12 ? 'PM' : 'AM';
        return '$hour $suffix';
      case ChartRange.oneDay:
      case ChartRange.sevenDays:
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return days[(time.weekday - 1).clamp(0, 6)];
      case ChartRange.twelveHours:
        final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
        final suffix = time.hour >= 12 ? 'PM' : 'AM';
        return '$hour12 $suffix';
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
