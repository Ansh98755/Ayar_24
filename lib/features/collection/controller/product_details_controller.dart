import 'package:ayar_app/features/collection/model/product_details_models.dart';
import 'package:ayar_app/features/collection/repository/product_details_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailsState {
  const ProductDetailsState({
    this.productDetails,
    this.loading = false,
    this.error,
    this.selectedWeightAttributeId,
    this.selectedWeightValueId,
    this.attributeChangeResponse,
    this.updatingAttributes = false,
  });

  final ProductDetails? productDetails;
  final bool loading;
  final String? error;
  final int? selectedWeightAttributeId;
  final int? selectedWeightValueId;
  final ProductAttributeChangeResponse? attributeChangeResponse;
  final bool updatingAttributes;

  ProductDetailsState copyWith({
    ProductDetails? productDetails,
    bool? loading,
    String? error,
    int? selectedWeightAttributeId,
    int? selectedWeightValueId,
    ProductAttributeChangeResponse? attributeChangeResponse,
    bool? updatingAttributes,
  }) {
    return ProductDetailsState(
      productDetails: productDetails ?? this.productDetails,
      loading: loading ?? this.loading,
      error: error ?? this.error,
      selectedWeightAttributeId:
          selectedWeightAttributeId ?? this.selectedWeightAttributeId,
      selectedWeightValueId:
          selectedWeightValueId ?? this.selectedWeightValueId,
      attributeChangeResponse:
          attributeChangeResponse ?? this.attributeChangeResponse,
      updatingAttributes: updatingAttributes ?? this.updatingAttributes,
    );
  }

  ProductAttributeValue? get selectedWeightValue {
    if (selectedWeightAttributeId == null ||
        selectedWeightValueId == null ||
        productDetails == null) {
      return null;
    }
    final attribute = productDetails!.productAttributes.firstWhere(
      (attr) => attr.id == selectedWeightAttributeId,
      orElse: () => productDetails!.productAttributes.first,
    );
    final values = attribute.values;
    return values.firstWhere(
      (val) => val.id == selectedWeightValueId,
      orElse: () => values.first,
    );
  }

  double get currentPrice {
    // If attribute change response exists, use its price
    if (attributeChangeResponse != null) {
      final priceStr = attributeChangeResponse!.price;
      final priceValueMatch = RegExp(r'([\d.]+)').firstMatch(priceStr);
      if (priceValueMatch != null) {
        return double.tryParse(priceValueMatch.group(1) ?? '0') ?? 0.0;
      }
    }
    // Otherwise use base price with adjustment
    final basePrice = productDetails?.productPrice.priceValue ?? 0.0;
    final adjustment = selectedWeightValue?.priceAdjustmentValue ?? 0.0;
    return basePrice + adjustment;
  }

  String? get currentSku {
    // If attribute change response exists, use its SKU
    if (attributeChangeResponse != null &&
        attributeChangeResponse!.sku != null) {
      return attributeChangeResponse!.sku;
    }
    // Otherwise use product details SKU
    return productDetails?.productPrice.sku ?? productDetails?.sku;
  }

  String get currentStockAvailability {
    // If attribute change response exists, use its stock availability
    if (attributeChangeResponse != null) {
      return attributeChangeResponse!.stockAvailability;
    }
    // Otherwise use product details stock availability
    return productDetails?.stockAvailability ??
        (productDetails?.inStock == true ? 'In stock' : 'Out of stock');
  }

  /// True when product has explicit availability data to show; hide availability block when false.
  bool get hasStockAvailability {
    if (attributeChangeResponse != null) {
      final s = attributeChangeResponse!.stockAvailability;
      return s.isNotEmpty;
    }
    final s = productDetails?.stockAvailability;
    return s != null && s.isNotEmpty;
  }

  String? get currentProductWeight {
    // If attribute change response exists, use its product weight
    if (attributeChangeResponse != null) {
      return attributeChangeResponse!.productWeight;
    }
    // Otherwise use product details product weight
    return productDetails?.productPrice.productWeight;
  }
}

class ProductDetailsController extends StateNotifier<ProductDetailsState> {
  ProductDetailsController(this._repository)
    : super(const ProductDetailsState());

  final ProductDetailsRepository _repository;

  Future<void> loadProductDetails(int productId) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final details = await _repository.getProductDetails(productId);

      // Auto-select first weight if available
      int? selectedAttrId;
      int? selectedValueId;
      if (details.productAttributes.isNotEmpty) {
        final weightAttribute = details.productAttributes.first;
        selectedAttrId = weightAttribute.id;
        final values = weightAttribute.values;
        if (values.isNotEmpty) {
          // Find pre-selected or use first
          final preSelected = values.firstWhere(
            (val) => val.isPreSelected,
            orElse: () => values.first,
          );
          selectedValueId = preSelected.id;
        }
      }

      state = state.copyWith(
        productDetails: details,
        loading: false,
        selectedWeightAttributeId: selectedAttrId,
        selectedWeightValueId: selectedValueId,
      );

      // If a weight is selected, call API to get updated price
      if (selectedAttrId != null && selectedValueId != null) {
        try {
          final response = await _repository.changeProductAttributes(
            productId: details.id,
            attributes: [
              {
                'attributeId': selectedAttrId,
                'attributeValue': selectedValueId.toString(),
              },
            ],
          );
          state = state.copyWith(attributeChangeResponse: response);
        } catch (e) {
          // Don't fail the whole load if attribute change fails
          debugPrint(
            '[ProductDetailsController] Failed to load attribute change: $e',
          );
        }
      }
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  /// Refreshes product details and price in background without showing loading.
  /// Used when the 15s app bar price cycle completes so only prices update smoothly.
  Future<void> refreshProductDetailsInBackground(int productId) async {
    if (state.productDetails == null) return;
    try {
      final details = await _repository.getProductDetails(productId);
      final currentAttrId = state.selectedWeightAttributeId;
      final currentValueId = state.selectedWeightValueId;

      state = state.copyWith(productDetails: details);

      if (currentAttrId != null && currentValueId != null) {
        try {
          final response = await _repository.changeProductAttributes(
            productId: details.id,
            attributes: [
              {
                'attributeId': currentAttrId,
                'attributeValue': currentValueId.toString(),
              },
            ],
          );
          state = state.copyWith(attributeChangeResponse: response);
        } catch (e) {
          debugPrint(
            '[ProductDetailsController] Background refresh attribute change: $e',
          );
        }
      }
    } catch (e) {
      debugPrint('[ProductDetailsController] Background refresh failed: $e');
    }
  }

  Future<void> selectWeight(int attributeId, int valueId) async {
    // Update selected weight immediately
    state = state.copyWith(
      selectedWeightAttributeId: attributeId,
      selectedWeightValueId: valueId,
    );

    // If product details exist, call API to get updated price
    if (state.productDetails != null) {
      state = state.copyWith(updatingAttributes: true);
      try {
        final response = await _repository.changeProductAttributes(
          productId: state.productDetails!.id,
          attributes: [
            {'attributeId': attributeId, 'attributeValue': valueId.toString()},
          ],
        );
        state = state.copyWith(
          attributeChangeResponse: response,
          updatingAttributes: false,
        );
      } catch (e) {
        state = state.copyWith(updatingAttributes: false, error: e.toString());
      }
    }
  }
}

final productDetailsControllerProvider = StateNotifierProvider.family<
  ProductDetailsController,
  ProductDetailsState,
  int
>((ref, productId) {
  final repository = ref.read(productDetailsRepositoryProvider);
  final controller = ProductDetailsController(repository);
  controller.loadProductDetails(productId);
  return controller;
});
