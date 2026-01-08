import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:ayar_app/features/profile/repository/order_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderListState {
  const OrderListState({
    this.orders = const [],
    this.loading = false,
    this.error,
    this.requiresAuth = false,
    this.hasLoaded = false,
  });

  final List<OrderDto> orders;
  final bool loading;
  final String? error;
  final bool requiresAuth;
  final bool hasLoaded;

  OrderListState copyWith({
    List<OrderDto>? orders,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
    bool? hasLoaded,
  }) {
    return OrderListState(
      orders: orders ?? this.orders,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class OrderListController extends StateNotifier<OrderListState> {
  OrderListController(this._ref) : super(const OrderListState());

  final Ref _ref;

  OrderRepository get _repo => _ref.read(orderRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if ((state.loading && !force) || (state.hasLoaded && !force)) return;

    final sessionAsync = _ref.read(appSessionControllerProvider);
    final session = sessionAsync.valueOrNull;
    if (sessionAsync.isLoading && session == null) {
      state = state.copyWith(
        loading: true,
        requiresAuth: false,
        error: null,
      );
      return;
    }

    final hasToken = session?.authToken?.isNotEmpty ?? false;
    if (session == null || !session.loggedIn || !hasToken) {
      state = state.copyWith(
        loading: false,
        requiresAuth: true,
        error: null,
        orders: const [],
        hasLoaded: true,
      );
      return;
    }

    state = state.copyWith(
      loading: true,
      error: null,
      requiresAuth: false,
    );
    try {
      final orders = await _repo.getCustomerOrders();
      state = state.copyWith(
        orders: orders,
        loading: false,
        error: null,
        requiresAuth: false,
        hasLoaded: true,
      );
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      if (unauthorized) {
        state = state.copyWith(
          loading: false,
          orders: const [],
          error: null,
          requiresAuth: true,
          hasLoaded: true,
        );
      } else {
        state = state.copyWith(
          loading: false,
          error: e.toString(),
          requiresAuth: false,
          hasLoaded: true,
        );
      }
    }
  }

  void clear() {
    state = const OrderListState();
  }
}

final orderListControllerProvider =
    StateNotifierProvider<OrderListController, OrderListState>((ref) {
  return OrderListController(ref);
});

// Order Details State
class OrderDetailsState {
  const OrderDetailsState({
    this.orderDetails,
    this.loading = false,
    this.error,
    this.requiresAuth = false,
  });

  final OrderDetailsDto? orderDetails;
  final bool loading;
  final String? error;
  final bool requiresAuth;

  OrderDetailsState copyWith({
    Object? orderDetails = _sentinel,
    bool? loading,
    Object? error = _sentinel,
    bool? requiresAuth,
  }) {
    return OrderDetailsState(
      orderDetails: identical(orderDetails, _sentinel)
          ? this.orderDetails
          : orderDetails as OrderDetailsDto?,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
    );
  }

  static const _sentinel = Object();
}

class OrderDetailsController extends StateNotifier<OrderDetailsState> {
  OrderDetailsController(this._ref) : super(const OrderDetailsState());

  final Ref _ref;

  OrderRepository get _repo => _ref.read(orderRepositoryProvider);

  Future<void> loadOrderDetails(int orderId) async {
    if (state.loading) return;

    state = state.copyWith(
      loading: true,
      error: null,
      requiresAuth: false,
    );
    try {
      final orderDetails = await _repo.getOrderDetails(orderId);
      state = state.copyWith(
        orderDetails: orderDetails,
        loading: false,
        error: null,
        requiresAuth: false,
      );
    } catch (e) {
      final unauthorized = e is ApiException && e.statusCode == 401;
      state = state.copyWith(
        loading: false,
        requiresAuth: unauthorized,
        error: unauthorized ? null : e.toString(),
      );
    }
  }

  void clear() {
    state = const OrderDetailsState();
  }
}

final orderDetailsControllerProvider =
    StateNotifierProvider<OrderDetailsController, OrderDetailsState>((ref) {
  return OrderDetailsController(ref);
});
