import 'package:ayar_app/features/country/model/country.dart';
import 'package:ayar_app/features/country/repository/country_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'country_controller.g.dart';

class CountryState {
  const CountryState({
    required this.countries,
    required this.selected,
    this.loading = false,
    this.errorMessage,
  });

  final List<Country> countries;
  final Country selected;
  final bool loading;
  final String? errorMessage;

  CountryState copyWith({
    List<Country>? countries,
    Country? selected,
    bool? loading,
    Object? errorMessage = _sentinel,
  }) {
    return CountryState(
      countries: countries ?? this.countries,
      selected: selected ?? this.selected,
      loading: loading ?? this.loading,
      errorMessage:
          identical(errorMessage, _sentinel)
              ? this.errorMessage
              : errorMessage as String?,
    );
  }

  static const _sentinel = Object();
}

@Riverpod(keepAlive: true)
class CountryController extends _$CountryController {
  static const _selectedCountryKey = 'selected_country_id';
  SharedPreferences? _prefs;

  @override
  CountryState build() {
    final initial = const CountryState(
      countries: [Country.fallback],
      selected: Country.fallback,
      loading: true,
    );
    // Defer loading until after initial state is set to avoid reading
    // uninitialized provider state.
    Future.microtask(_loadCountries);
    return initial;
  }

  Future<void> refresh() => _loadCountries();

  Future<void> select(Country country) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_selectedCountryKey, country.id);
    state = state.copyWith(selected: country);
  }

  Future<void> _loadCountries() async {
    state = state.copyWith(loading: true, errorMessage: null);
    try {
      final repo = ref.read(countryRepositoryProvider);
      final prefs = await _getPrefs();
      final savedId = prefs.getInt(_selectedCountryKey);
      final countries = await repo.getAllCountries();
      final selected = _resolveSelected(countries, savedId);
      state = state.copyWith(
        countries: countries,
        selected: selected,
        loading: false,
      );
    } catch (error) {
      state = state.copyWith(
        loading: false,
        errorMessage: '$error',
      );
    }
  }

  Country _resolveSelected(List<Country> countries, int? savedId) {
    if (countries.isEmpty) return state.selected;
    Country? selected;
    if (savedId != null) {
      for (final country in countries) {
        if (country.id == savedId) {
          selected = country;
          break;
        }
      }
    }
    selected ??=
        countries.firstWhere(
          (c) => c.iso.toUpperCase() == 'KW',
          orElse: () => countries.first,
        );
    return selected;
  }

  Future<SharedPreferences> _getPrefs() async {
    final existing = _prefs;
    if (existing != null) return existing;
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    return prefs;
  }
}
