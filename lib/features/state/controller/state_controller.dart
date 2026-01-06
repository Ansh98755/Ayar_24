import 'package:ayar_app/features/state/model/state.dart';
import 'package:ayar_app/features/state/repository/state_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'state_controller.g.dart';

class StateListState {
  const StateListState({
    required this.states,
    this.loading = false,
    this.errorMessage,
  });

  final List<State> states;
  final bool loading;
  final String? errorMessage;

  StateListState copyWith({
    List<State>? states,
    bool? loading,
    Object? errorMessage = _sentinel,
  }) {
    return StateListState(
      states: states ?? this.states,
      loading: loading ?? this.loading,
      errorMessage:
          identical(errorMessage, _sentinel)
              ? this.errorMessage
              : errorMessage as String?,
    );
  }

  static const _sentinel = Object();
}

/// Controller for managing states by country ID.
/// 
/// This provider automatically loads states when a country ID is provided.
/// States are cached per country ID for high performance.
/// 
/// Usage:
/// ```dart
/// final stateList = ref.watch(stateListControllerProvider(countryId: 121));
/// ```
@Riverpod(keepAlive: true)
class StateListController extends _$StateListController {
  // Cache to store states by country ID for high performance
  static final Map<int, List<State>> _cache = {};

  @override
  StateListState build(int countryId) {
    // Check cache first
    final cached = _cache[countryId];
    if (cached != null) {
      return StateListState(states: cached);
    }

    // Start with empty state and load asynchronously
    final initial = const StateListState(states: [], loading: true);
    Future.microtask(() => _loadStates(countryId));
    return initial;
  }

  /// Refreshes the states for the current country ID.
  Future<void> refresh() async {
    await _loadStates(countryId);
  }

  /// Loads states for a given country ID.
  Future<void> _loadStates(int countryId) async {
    debugPrint('[StateListController] Loading states for countryId: $countryId');
    state = state.copyWith(loading: true, errorMessage: null);
    
    try {
      final repo = ref.read(stateRepositoryProvider);
      final states = await repo.getStatesByCountryId(countryId);
      
      debugPrint('[StateListController] Loaded ${states.length} states');
      for (final s in states) {
        debugPrint('[StateListController] State: ${s.id} - ${s.name}');
      }
      
      // Cache the results
      _cache[countryId] = states;
      
      state = state.copyWith(
        states: states,
        loading: false,
      );
    } catch (error) {
      debugPrint('[StateListController] Error loading states: $error');
      state = state.copyWith(
        loading: false,
        errorMessage: '$error',
      );
    }
  }

  /// Clears the cache for a specific country or all countries.
  static void clearCache({int? countryId}) {
    if (countryId != null) {
      _cache.remove(countryId);
    } else {
      _cache.clear();
    }
  }
}

