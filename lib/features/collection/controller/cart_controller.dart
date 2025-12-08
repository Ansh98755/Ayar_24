import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/collection/model/cart_models.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/repository/cart_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartState {
  const CartState({
    this.cart = CartDto.empty,
    this.summary = CartSummaryDto.empty,
    this.loading = false,
    this.updating = false,
    this.errorMessage,
    this.initialized = false,
  });

  final CartDto cart;
  final CartSummaryDto summary;
  final bool loading;
  final bool updating;
  final String? errorMessage;
  final bool initialized;

  CartState copyWith({
    CartDto? cart,
    CartSummaryDto? summary,
    bool? loading,
    bool? updating,
    Object? errorMessage = _sentinel,
    bool? initialized,
  }) {
    return CartState(
      cart: cart ?? this.cart,
      summary: summary ?? this.summary,
      loading: loading ?? this.loading,
      updating: updating ?? this.updating,
      errorMessage:
          identical(errorMessage, _sentinel)
              ? this.errorMessage
              : errorMessage as String?,
      initialized: initialized ?? this.initialized,
    );
  }

  static const _sentinel = Object();
}

class CartController extends ChangeNotifier {
  CartController(this._ref);

  final Ref _ref;
  CartState _state = const CartState();

  CartState get state => _state;

  List<CartItemModel> get items => _state.cart.items;
  bool get isEmpty => items.isEmpty;
  int get totalItems => _state.cart.totalProducts;
  double get subtotalValue => _state.cart.subTotalValue;
  String get subtotalLabel =>
      _state.cart.subTotal.isNotEmpty
          ? _state.cart.subTotal
          : _state.summary.subTotal ?? '';
  bool get isLoading => _state.loading;
  bool get isUpdating => _state.updating;
  String? get errorMessage => _state.errorMessage;
  bool get initialized => _state.initialized;

  CartItemModel? itemForProduct(int productId) {
    for (final item in items) {
      if (item.productId == productId) return item;
    }
    return null;
  }

  int quantityForProduct(int productId) =>
      itemForProduct(productId)?.quantity ?? 0;

  Future<void> ensureLoaded() async {
    if (_state.initialized || _state.loading) return;
    await loadCart();
  }

  Future<void> loadCart() async {
    if (!_hasToken()) {
      _setState(
        _state.copyWith(
          initialized: true,
          cart: CartDto.empty,
          summary: CartSummaryDto.empty,
        ),
      );
      return;
    }
    _setState(_state.copyWith(loading: true, errorMessage: null));
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.getCart();
      final summary = await repo.getCartSummary();
      _setState(
        _state.copyWith(
          loading: false,
          initialized: true,
          cart: cart,
          summary: summary,
          errorMessage: null,
        ),
      );
    } catch (e) {
      _setState(
        _state.copyWith(
          loading: false,
          initialized: true,
          errorMessage: _messageFromError(e),
        ),
      );
    }
  }

  Future<bool> addProduct(
    CategoryProduct product, {
    int quantity = 1,
    BuildContext? context,
  }) async {
    final qty = quantity <= 0 ? 1 : quantity;
    if (!await _ensureAuthenticated(context)) return false;
    _setState(_state.copyWith(updating: true, errorMessage: null));
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.addToCart(
        productId: product.id,
        quantity: qty,
      );
      final summary = await repo.getCartSummary();
      _setState(
        _state.copyWith(
          cart: cart,
          summary: summary,
          updating: false,
          errorMessage: null,
          initialized: true,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        _state.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> incrementProduct(
    CategoryProduct product, {
    BuildContext? context,
  }) async {
    final existing = itemForProduct(product.id);
    if (existing == null) {
      return addProduct(product, quantity: 1, context: context);
    }
    return updateQuantity(
      existing.id,
      existing.quantity + 1,
      context: context,
    );
  }

  Future<bool> decrementProduct(
    CategoryProduct product, {
    BuildContext? context,
  }) async {
    final existing = itemForProduct(product.id);
    if (existing == null) return false;
    final nextQty = existing.quantity - 1;
    if (nextQty <= 0) {
      return removeItem(existing.id, context: context);
    }
    return updateQuantity(existing.id, nextQty, context: context);
  }

  Future<bool> updateQuantity(
    int cartItemId,
    int quantity, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;
    _setState(_state.copyWith(updating: true, errorMessage: null));
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );
      final summary = await repo.getCartSummary();
      _setState(
        _state.copyWith(
          cart: cart,
          summary: summary,
          updating: false,
          errorMessage: null,
          initialized: true,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        _state.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> removeItem(int cartItemId, {BuildContext? context}) async {
    if (!await _ensureAuthenticated(context)) return false;
    _setState(_state.copyWith(updating: true, errorMessage: null));
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.removeCartItem(cartItemId);
      final summary = await repo.getCartSummary();
      _setState(
        _state.copyWith(
          cart: cart,
          summary: summary,
          updating: false,
          errorMessage: null,
          initialized: true,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        _state.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> clearCart({BuildContext? context}) async {
    if (!await _ensureAuthenticated(context)) return false;
    _setState(_state.copyWith(updating: true, errorMessage: null));
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.clearCart();
      final summary = await repo.getCartSummary();
      _setState(
        _state.copyWith(
          cart: cart,
          summary: summary,
          updating: false,
          initialized: true,
          errorMessage: null,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        _state.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
      return false;
    }
  }

  void _setError(String message) {
    _setState(_state.copyWith(errorMessage: message, updating: false));
  }

  void _setState(CartState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<bool> _ensureAuthenticated(BuildContext? context) async {
    if (_hasToken()) return true;
    if (context == null) {
      _setError('Please log in to update cart.');
      return false;
    }
    return _promptLogin(context);
  }

  Future<bool> _promptLogin(BuildContext context) async {
    final router = _ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (result == null) {
      _setError('Please log in to update cart.');
      return false;
    }

    if (result.kycRequired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushNamed(
          AppRouter.kyc,
          arguments: KycArguments(phoneNumber: result.phoneNumber),
        );
      });
      _setError('Please complete KYC to continue.');
      return false;
    }

    await _ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    await loadCart();
    return _hasToken();
  }

  bool _hasToken() {
    final session = _ref.read(appSessionControllerProvider).valueOrNull;
    return session?.authToken?.isNotEmpty == true;
  }

  String _messageFromError(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}

final cartControllerProvider = ChangeNotifierProvider<CartController>(
  (ref) => CartController(ref),
);
