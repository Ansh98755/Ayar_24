import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:ayar_app/features/profile/data/price_calculator_models.dart';
import 'package:ayar_app/features/profile/repository/price_calculator_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PriceCalculatorState {
  const PriceCalculatorState({
    this.weight = 1.0,
    this.loading = false,
    this.error,
    this.goldPrices = const [],
    this.silverPrices = const [],
    this.hasLoaded = false,
  });

  final double weight;
  final bool loading;
  final String? error;
  final List<CalculatedMetalPrice> goldPrices;
  final List<CalculatedMetalPrice> silverPrices;
  final bool hasLoaded;

  PriceCalculatorState copyWith({
    double? weight,
    bool? loading,
    Object? error = _sentinel,
    List<CalculatedMetalPrice>? goldPrices,
    List<CalculatedMetalPrice>? silverPrices,
    bool? hasLoaded,
  }) {
    return PriceCalculatorState(
      weight: weight ?? this.weight,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      goldPrices: goldPrices ?? this.goldPrices,
      silverPrices: silverPrices ?? this.silverPrices,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class PriceCalculatorController extends StateNotifier<PriceCalculatorState> {
  PriceCalculatorController(this._ref) : super(const PriceCalculatorState());

  final Ref _ref;

  PriceCalculatorRepository get _repo =>
      _ref.read(priceCalculatorRepositoryProvider);

  Future<void> calculate(double weight) async {
    if (weight <= 0) {
      state = state.copyWith(
        weight: weight,
        error: 'Enter a weight greater than 0',
        goldPrices: const [],
        silverPrices: const [],
        hasLoaded: true,
        loading: false,
      );
      return;
    }

    state = state.copyWith(weight: weight, loading: true, error: null);
    try {
      final results = await _repo.calculate(weight: weight);
      state = state.copyWith(
        loading: false,
        error: null,
        hasLoaded: true,
        goldPrices: results.where((e) => e.metal == MetalType.gold).toList(),
        silverPrices:
            results.where((e) => e.metal == MetalType.silver).toList(),
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
        hasLoaded: true,
      );
    }
  }
}

final priceCalculatorControllerProvider =
    StateNotifierProvider<PriceCalculatorController, PriceCalculatorState>(
      (ref) => PriceCalculatorController(ref),
    );
