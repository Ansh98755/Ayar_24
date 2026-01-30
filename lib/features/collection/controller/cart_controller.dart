import 'dart:async';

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
    this.updatingCartItemId,
    this.errorMessage,
    this.initialized = false,
  });

  final CartDto cart;
  final CartSummaryDto summary;
  final bool loading;
  final bool updating;

  /// When non-null, only this cart item's quantity/remove is in progress (for per-tile loader).
  final int? updatingCartItemId;
  final String? errorMessage;
  final bool initialized;

  CartState copyWith({
    CartDto? cart,
    CartSummaryDto? summary,
    bool? loading,
    bool? updating,
    Object? updatingCartItemId = _sentinel,
    Object? errorMessage = _sentinel,
    bool? initialized,
  }) {
    return CartState(
      cart: cart ?? this.cart,
      summary: summary ?? this.summary,
      loading: loading ?? this.loading,
      updating: updating ?? this.updating,
      updatingCartItemId:
          identical(updatingCartItemId, _sentinel)
              ? this.updatingCartItemId
              : updatingCartItemId as int?,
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

  /// Id of the cart item whose quantity/remove is in progress; null otherwise.
  int? get updatingCartItemId => _state.updatingCartItemId;
  String? get errorMessage => _state.errorMessage;
  bool get initialized => _state.initialized;

  /// Finds a cart line that matches [productId] and optionally [weight] / [attributeInfo].
  /// When weight/attributeInfo are null, returns the first item with that productId (backward compat).
  /// Use weight/attributeInfo so the same product with different weights is treated as separate lines.
  CartItemModel? itemForProduct(
    int productId, {
    String? weight,
    String? attributeInfo,
  }) {
    final w = weight?.trim();
    final a = attributeInfo?.trim();
    for (final item in items) {
      if (item.productId != productId) continue;
      if (w != null && (item.weight?.trim() ?? '') != w) continue;
      if (a != null && (item.attributeInfo?.trim() ?? '') != a) continue;
      return item;
    }
    return null;
  }

  int quantityForProduct(
    int productId, {
    String? weight,
    String? attributeInfo,
  }) =>
      itemForProduct(
        productId,
        weight: weight,
        attributeInfo: attributeInfo,
      )?.quantity ??
      0;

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
    List<Map<String, dynamic>>? attributes,
    String? weightForMatching,
    String? attributeInfoForMatching,
    BuildContext? context,
  }) async {
    final qty = quantity <= 0 ? 1 : quantity;
    if (!await _ensureAuthenticated(context)) return false;

    // Store previous state for rollback
    final previousState = _state;

    // Optimistic update: Immediately update UI (match by productId + weight so same product different weight = new line)
    _applyOptimisticAdd(
      product,
      qty,
      weightForMatching: weightForMatching,
      attributeInfoForMatching: attributeInfoForMatching,
    );

    // Make API call in background (non-blocking)
    Future.microtask(
      () => _addProductToServer(
        product,
        qty,
        previousState,
        attributes: attributes,
      ),
    );

    return true;
  }

  /// Adds product to cart and awaits the API response. Use when UI should show
  /// loader and only show success after server confirms (e.g. product details screen).
  /// Returns true only when the add-to-cart API succeeds; cart state and badge update on success.
  Future<bool> addProductAndAwait(
    CategoryProduct product, {
    int quantity = 1,
    List<Map<String, dynamic>>? attributes,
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
        attributes: attributes,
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
        _state.copyWith(updating: false, errorMessage: _messageFromError(e)),
      );
      return false;
    }
  }

  void _applyOptimisticAdd(
    CategoryProduct product,
    int quantity, {
    String? weightForMatching,
    String? attributeInfoForMatching,
  }) {
    final existingItem = itemForProduct(
      product.id,
      weight: weightForMatching,
      attributeInfo: attributeInfoForMatching,
    );
    final currentCart = _state.cart;

    if (existingItem != null) {
      // Same product + same weight/attributes: increment quantity of that line only
      final updatedItems =
          currentCart.items.map((item) {
            if (item.id == existingItem.id) {
              final newQty = item.quantity + quantity;
              final newSubTotalValue = item.unitPriceValue * newQty;
              return CartItemModel(
                id: item.id,
                productId: item.productId,
                productName: item.productName,
                productSeName: item.productSeName,
                sku: item.sku,
                pictureUrl: item.pictureUrl,
                unitPrice: item.unitPrice,
                unitPriceValue: item.unitPriceValue,
                subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
                subTotalValue: newSubTotalValue,
                quantity: newQty,
                attributeInfo: item.attributeInfo,
                weight: item.weight,
                allowItemEditing: item.allowItemEditing,
                warnings: item.warnings,
              );
            }
            return item;
          }).toList();

      final newSubTotalValue = updatedItems.fold<double>(
        0,
        (sum, item) => sum + item.subTotalValue,
      );
      final newTotalProducts = updatedItems.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

      final optimisticCart = CartDto(
        items: updatedItems,
        subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
        subTotalValue: newSubTotalValue,
        orderTotal: currentCart.orderTotal,
        orderTotalValue: currentCart.orderTotalValue,
        totalProducts: newTotalProducts,
        isEditable: currentCart.isEditable,
        warnings: currentCart.warnings,
        minOrderSubtotalWarning: currentCart.minOrderSubtotalWarning,
      );

      final optimisticSummary = CartSummaryDto(
        items: updatedItems,
        totalProducts: newTotalProducts,
        subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
        subTotalValue: newSubTotalValue,
        displayShoppingCartButton: _state.summary.displayShoppingCartButton,
        displayCheckoutButton: _state.summary.displayCheckoutButton,
      );

      _setState(
        _state.copyWith(
          cart: optimisticCart,
          summary: optimisticSummary,
          updating: false,
          errorMessage: null,
        ),
      );
    } else {
      // New line (e.g. same product, different weight): add as separate cart line
      final tempItemId = DateTime.now().millisecondsSinceEpoch; // Temporary ID
      final newItem = CartItemModel(
        id: tempItemId,
        productId: product.id,
        productName: product.name,
        productSeName: product.seName,
        sku: product.sku,
        pictureUrl: product.imageUrl,
        unitPrice: '${product.price.toStringAsFixed(3)} KD',
        unitPriceValue: product.price,
        subTotal: '${(product.price * quantity).toStringAsFixed(3)} KD',
        subTotalValue: product.price * quantity,
        quantity: quantity,
        attributeInfo: attributeInfoForMatching,
        weight: weightForMatching,
        allowItemEditing: true,
        warnings: const [],
      );

      final updatedItems = [...currentCart.items, newItem];
      final newSubTotalValue = updatedItems.fold<double>(
        0,
        (sum, item) => sum + item.subTotalValue,
      );
      final newTotalProducts = updatedItems.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

      final optimisticCart = CartDto(
        items: updatedItems,
        subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
        subTotalValue: newSubTotalValue,
        orderTotal: currentCart.orderTotal,
        orderTotalValue: currentCart.orderTotalValue,
        totalProducts: newTotalProducts,
        isEditable: currentCart.isEditable,
        warnings: currentCart.warnings,
        minOrderSubtotalWarning: currentCart.minOrderSubtotalWarning,
      );

      final optimisticSummary = CartSummaryDto(
        items: updatedItems,
        totalProducts: newTotalProducts,
        subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
        subTotalValue: newSubTotalValue,
        displayShoppingCartButton: _state.summary.displayShoppingCartButton,
        displayCheckoutButton: _state.summary.displayCheckoutButton,
      );

      _setState(
        _state.copyWith(
          cart: optimisticCart,
          summary: optimisticSummary,
          updating: false,
          errorMessage: null,
        ),
      );
    }
  }

  Future<void> _addProductToServer(
    CategoryProduct product,
    int quantity,
    CartState previousState, {
    List<Map<String, dynamic>>? attributes,
  }) async {
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.addToCart(
        productId: product.id,
        quantity: quantity,
        attributes: attributes,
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
    } catch (e) {
      // Rollback on error
      _setState(
        previousState.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
    }
  }

  Future<bool> incrementProduct(
    CategoryProduct product, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;

    final existing = itemForProduct(product.id);
    if (existing == null) {
      // Use addProduct which already has optimistic update
      return addProduct(product, quantity: 1, context: context);
    }

    // Store previous state for rollback
    final previousState = _state;
    final newQuantity = existing.quantity + 1;

    // Optimistic update: Immediately update UI
    _applyOptimisticQuantityUpdate(existing.id, newQuantity);

    // Make API call in background (non-blocking)
    Future.microtask(
      () => _updateQuantityOnServer(existing.id, newQuantity, previousState),
    );

    return true;
  }

  Future<bool> decrementProduct(
    CategoryProduct product, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;

    final existing = itemForProduct(product.id);
    if (existing == null) return false;

    final nextQty = existing.quantity - 1;
    if (nextQty <= 0) {
      // Store previous state for rollback
      final previousState = _state;

      // Optimistic update: Remove item immediately
      _applyOptimisticRemove(existing.id);

      // Make API call in background (non-blocking)
      Future.microtask(() => _removeItemFromServer(existing.id, previousState));

      return true;
    }

    // Store previous state for rollback
    final previousState = _state;

    // Optimistic update: Immediately update UI
    _applyOptimisticQuantityUpdate(existing.id, nextQty);

    // Make API call in background (non-blocking)
    Future.microtask(
      () => _updateQuantityOnServer(existing.id, nextQty, previousState),
    );

    return true;
  }

  void _applyOptimisticQuantityUpdate(int cartItemId, int newQuantity) {
    final currentCart = _state.cart;
    final updatedItems =
        currentCart.items.map((item) {
          if (item.id == cartItemId) {
            final newSubTotalValue = item.unitPriceValue * newQuantity;
            return CartItemModel(
              id: item.id,
              productId: item.productId,
              productName: item.productName,
              productSeName: item.productSeName,
              sku: item.sku,
              pictureUrl: item.pictureUrl,
              unitPrice: item.unitPrice,
              unitPriceValue: item.unitPriceValue,
              subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
              subTotalValue: newSubTotalValue,
              quantity: newQuantity,
              attributeInfo: item.attributeInfo,
              allowItemEditing: item.allowItemEditing,
              warnings: item.warnings,
            );
          }
          return item;
        }).toList();

    final newSubTotalValue = updatedItems.fold<double>(
      0,
      (sum, item) => sum + item.subTotalValue,
    );
    final newTotalProducts = updatedItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final optimisticCart = CartDto(
      items: updatedItems,
      subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
      subTotalValue: newSubTotalValue,
      orderTotal: currentCart.orderTotal,
      orderTotalValue: currentCart.orderTotalValue,
      totalProducts: newTotalProducts,
      isEditable: currentCart.isEditable,
      warnings: currentCart.warnings,
      minOrderSubtotalWarning: currentCart.minOrderSubtotalWarning,
    );

    final optimisticSummary = CartSummaryDto(
      items: updatedItems,
      totalProducts: newTotalProducts,
      subTotal: '${newSubTotalValue.toStringAsFixed(3)} KD',
      subTotalValue: newSubTotalValue,
      displayShoppingCartButton: _state.summary.displayShoppingCartButton,
      displayCheckoutButton: _state.summary.displayCheckoutButton,
    );

    _setState(
      _state.copyWith(
        cart: optimisticCart,
        summary: optimisticSummary,
        updating: false,
        errorMessage: null,
      ),
    );
  }

  void _applyOptimisticRemove(int cartItemId) {
    final currentCart = _state.cart;
    final updatedItems =
        currentCart.items.where((item) => item.id != cartItemId).toList();

    final newSubTotalValue = updatedItems.fold<double>(
      0,
      (sum, item) => sum + item.subTotalValue,
    );
    final newTotalProducts = updatedItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final optimisticCart = CartDto(
      items: updatedItems,
      subTotal:
          updatedItems.isEmpty
              ? ''
              : '${newSubTotalValue.toStringAsFixed(3)} KD',
      subTotalValue: newSubTotalValue,
      orderTotal: currentCart.orderTotal,
      orderTotalValue: currentCart.orderTotalValue,
      totalProducts: newTotalProducts,
      isEditable: currentCart.isEditable,
      warnings: currentCart.warnings,
      minOrderSubtotalWarning: currentCart.minOrderSubtotalWarning,
    );

    final optimisticSummary = CartSummaryDto(
      items: updatedItems,
      totalProducts: newTotalProducts,
      subTotal:
          updatedItems.isEmpty
              ? ''
              : '${newSubTotalValue.toStringAsFixed(3)} KD',
      subTotalValue: newSubTotalValue,
      displayShoppingCartButton: _state.summary.displayShoppingCartButton,
      displayCheckoutButton: _state.summary.displayCheckoutButton,
    );

    _setState(
      _state.copyWith(
        cart: optimisticCart,
        summary: optimisticSummary,
        updating: false,
        errorMessage: null,
      ),
    );
  }

  Future<void> _updateQuantityOnServer(
    int cartItemId,
    int quantity,
    CartState previousState,
  ) async {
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
    } catch (e) {
      // Rollback on error
      _setState(
        previousState.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
    }
  }

  Future<void> _removeItemFromServer(
    int cartItemId,
    CartState previousState,
  ) async {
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
    } catch (e) {
      // Rollback on error
      _setState(
        previousState.copyWith(
          updating: false,
          errorMessage: _messageFromError(e),
        ),
      );
    }
  }

  Future<bool> updateQuantity(
    int cartItemId,
    int quantity, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;

    // Store previous state for rollback
    final previousState = _state;

    // Optimistic update: Immediately update UI
    _applyOptimisticQuantityUpdate(cartItemId, quantity);

    // Make API call in background (non-blocking)
    Future.microtask(
      () => _updateQuantityOnServer(cartItemId, quantity, previousState),
    );

    return true;
  }

  Future<bool> updateQuantityAndAwait(
    int cartItemId,
    int quantity, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;
    _setState(
      _state.copyWith(updatingCartItemId: cartItemId, errorMessage: null),
    );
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
          updatingCartItemId: null,
          errorMessage: null,
          initialized: true,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        _state.copyWith(
          updatingCartItemId: null,
          errorMessage: _messageFromError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> removeItem(int cartItemId, {BuildContext? context}) async {
    if (!await _ensureAuthenticated(context)) return false;

    // Store previous state for rollback
    final previousState = _state;

    // Optimistic update: Remove item immediately
    _applyOptimisticRemove(cartItemId);

    // Make API call in background (non-blocking)
    Future.microtask(() => _removeItemFromServer(cartItemId, previousState));

    return true;
  }

  Future<bool> removeItemAndAwait(
    int cartItemId, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;
    _setState(
      _state.copyWith(updatingCartItemId: cartItemId, errorMessage: null),
    );
    try {
      final repo = _ref.read(cartRepositoryProvider);
      final cart = await repo.removeCartItem(cartItemId);
      final summary = await repo.getCartSummary();
      _setState(
        _state.copyWith(
          cart: cart,
          summary: summary,
          updatingCartItemId: null,
          errorMessage: null,
          initialized: true,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        _state.copyWith(
          updatingCartItemId: null,
          errorMessage: _messageFromError(e),
        ),
      );
      return false;
    }
  }

  Future<bool> incrementProductAndAwait(
    CategoryProduct product, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;
    final existing = itemForProduct(product.id);
    if (existing == null) {
      return addProductAndAwait(product, quantity: 1, context: context);
    }
    return updateQuantityAndAwait(
      existing.id,
      existing.quantity + 1,
      context: context,
    );
  }

  Future<bool> decrementProductAndAwait(
    CategoryProduct product, {
    BuildContext? context,
  }) async {
    if (!await _ensureAuthenticated(context)) return false;
    final existing = itemForProduct(product.id);
    if (existing == null) return false;
    final nextQty = existing.quantity - 1;
    if (nextQty <= 0) {
      return removeItemAndAwait(existing.id, context: context);
    }
    return updateQuantityAndAwait(existing.id, nextQty, context: context);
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
        _state.copyWith(updating: false, errorMessage: _messageFromError(e)),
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
