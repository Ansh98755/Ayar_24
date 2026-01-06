// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$productReviewControllerHash() =>
    r'c95925b171a5e1a00ed5dd18ebcd44f2c4d548cb';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$ProductReviewController
    extends BuildlessNotifier<ProductReviewState> {
  late final int productId;

  ProductReviewState build(int productId);
}

/// Controller for managing product reviews.
///
/// This provider automatically loads reviews when a product ID is provided.
///
/// Usage:
/// ```dart
/// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
/// ```
///
/// Copied from [ProductReviewController].
@ProviderFor(ProductReviewController)
const productReviewControllerProvider = ProductReviewControllerFamily();

/// Controller for managing product reviews.
///
/// This provider automatically loads reviews when a product ID is provided.
///
/// Usage:
/// ```dart
/// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
/// ```
///
/// Copied from [ProductReviewController].
class ProductReviewControllerFamily extends Family<ProductReviewState> {
  /// Controller for managing product reviews.
  ///
  /// This provider automatically loads reviews when a product ID is provided.
  ///
  /// Usage:
  /// ```dart
  /// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
  /// ```
  ///
  /// Copied from [ProductReviewController].
  const ProductReviewControllerFamily();

  /// Controller for managing product reviews.
  ///
  /// This provider automatically loads reviews when a product ID is provided.
  ///
  /// Usage:
  /// ```dart
  /// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
  /// ```
  ///
  /// Copied from [ProductReviewController].
  ProductReviewControllerProvider call(int productId) {
    return ProductReviewControllerProvider(productId);
  }

  @override
  ProductReviewControllerProvider getProviderOverride(
    covariant ProductReviewControllerProvider provider,
  ) {
    return call(provider.productId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'productReviewControllerProvider';
}

/// Controller for managing product reviews.
///
/// This provider automatically loads reviews when a product ID is provided.
///
/// Usage:
/// ```dart
/// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
/// ```
///
/// Copied from [ProductReviewController].
class ProductReviewControllerProvider
    extends NotifierProviderImpl<ProductReviewController, ProductReviewState> {
  /// Controller for managing product reviews.
  ///
  /// This provider automatically loads reviews when a product ID is provided.
  ///
  /// Usage:
  /// ```dart
  /// final reviewState = ref.watch(productReviewControllerProvider(productId: 123));
  /// ```
  ///
  /// Copied from [ProductReviewController].
  ProductReviewControllerProvider(int productId)
    : this._internal(
        () => ProductReviewController()..productId = productId,
        from: productReviewControllerProvider,
        name: r'productReviewControllerProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$productReviewControllerHash,
        dependencies: ProductReviewControllerFamily._dependencies,
        allTransitiveDependencies:
            ProductReviewControllerFamily._allTransitiveDependencies,
        productId: productId,
      );

  ProductReviewControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.productId,
  }) : super.internal();

  final int productId;

  @override
  ProductReviewState runNotifierBuild(
    covariant ProductReviewController notifier,
  ) {
    return notifier.build(productId);
  }

  @override
  Override overrideWith(ProductReviewController Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProductReviewControllerProvider._internal(
        () => create()..productId = productId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        productId: productId,
      ),
    );
  }

  @override
  NotifierProviderElement<ProductReviewController, ProductReviewState>
  createElement() {
    return _ProductReviewControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductReviewControllerProvider &&
        other.productId == productId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, productId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ProductReviewControllerRef on NotifierProviderRef<ProductReviewState> {
  /// The parameter `productId` of this provider.
  int get productId;
}

class _ProductReviewControllerProviderElement
    extends NotifierProviderElement<ProductReviewController, ProductReviewState>
    with ProductReviewControllerRef {
  _ProductReviewControllerProviderElement(super.provider);

  @override
  int get productId => (origin as ProductReviewControllerProvider).productId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
