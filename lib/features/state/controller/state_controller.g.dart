// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$stateListControllerHash() =>
    r'961142f6eb70feb2801fc092025958135b1fdc9d';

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

abstract class _$StateListController extends BuildlessNotifier<StateListState> {
  late final int countryId;

  StateListState build(int countryId);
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
///
/// Copied from [StateListController].
@ProviderFor(StateListController)
const stateListControllerProvider = StateListControllerFamily();

/// Controller for managing states by country ID.
///
/// This provider automatically loads states when a country ID is provided.
/// States are cached per country ID for high performance.
///
/// Usage:
/// ```dart
/// final stateList = ref.watch(stateListControllerProvider(countryId: 121));
/// ```
///
/// Copied from [StateListController].
class StateListControllerFamily extends Family<StateListState> {
  /// Controller for managing states by country ID.
  ///
  /// This provider automatically loads states when a country ID is provided.
  /// States are cached per country ID for high performance.
  ///
  /// Usage:
  /// ```dart
  /// final stateList = ref.watch(stateListControllerProvider(countryId: 121));
  /// ```
  ///
  /// Copied from [StateListController].
  const StateListControllerFamily();

  /// Controller for managing states by country ID.
  ///
  /// This provider automatically loads states when a country ID is provided.
  /// States are cached per country ID for high performance.
  ///
  /// Usage:
  /// ```dart
  /// final stateList = ref.watch(stateListControllerProvider(countryId: 121));
  /// ```
  ///
  /// Copied from [StateListController].
  StateListControllerProvider call(int countryId) {
    return StateListControllerProvider(countryId);
  }

  @override
  StateListControllerProvider getProviderOverride(
    covariant StateListControllerProvider provider,
  ) {
    return call(provider.countryId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'stateListControllerProvider';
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
///
/// Copied from [StateListController].
class StateListControllerProvider
    extends NotifierProviderImpl<StateListController, StateListState> {
  /// Controller for managing states by country ID.
  ///
  /// This provider automatically loads states when a country ID is provided.
  /// States are cached per country ID for high performance.
  ///
  /// Usage:
  /// ```dart
  /// final stateList = ref.watch(stateListControllerProvider(countryId: 121));
  /// ```
  ///
  /// Copied from [StateListController].
  StateListControllerProvider(int countryId)
    : this._internal(
        () => StateListController()..countryId = countryId,
        from: stateListControllerProvider,
        name: r'stateListControllerProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$stateListControllerHash,
        dependencies: StateListControllerFamily._dependencies,
        allTransitiveDependencies:
            StateListControllerFamily._allTransitiveDependencies,
        countryId: countryId,
      );

  StateListControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.countryId,
  }) : super.internal();

  final int countryId;

  @override
  StateListState runNotifierBuild(covariant StateListController notifier) {
    return notifier.build(countryId);
  }

  @override
  Override overrideWith(StateListController Function() create) {
    return ProviderOverride(
      origin: this,
      override: StateListControllerProvider._internal(
        () => create()..countryId = countryId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        countryId: countryId,
      ),
    );
  }

  @override
  NotifierProviderElement<StateListController, StateListState> createElement() {
    return _StateListControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StateListControllerProvider && other.countryId == countryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, countryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StateListControllerRef on NotifierProviderRef<StateListState> {
  /// The parameter `countryId` of this provider.
  int get countryId;
}

class _StateListControllerProviderElement
    extends NotifierProviderElement<StateListController, StateListState>
    with StateListControllerRef {
  _StateListControllerProviderElement(super.provider);

  @override
  int get countryId => (origin as StateListControllerProvider).countryId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
