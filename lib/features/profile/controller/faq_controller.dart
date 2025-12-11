import 'package:ayar_app/features/profile/data/faq_models.dart';
import 'package:ayar_app/features/profile/repository/faq_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FaqState {
  const FaqState({
    this.items = const [],
    this.loading = false,
    this.error,
    this.hasLoaded = false,
  });

  final List<FaqEntry> items;
  final bool loading;
  final String? error;
  final bool hasLoaded;

  FaqState copyWith({
    List<FaqEntry>? items,
    bool? loading,
    Object? error = _sentinel,
    bool? hasLoaded,
  }) {
    return FaqState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class FaqController extends StateNotifier<FaqState> {
  FaqController(this._ref) : super(const FaqState());

  final Ref _ref;

  FaqRepository get _repo => _ref.read(faqRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if (state.loading || (state.hasLoaded && !force)) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final faqs = await _repo.getFaqs();
      state = state.copyWith(items: faqs, loading: false, hasLoaded: true);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final faqControllerProvider =
    StateNotifierProvider<FaqController, FaqState>((ref) {
  return FaqController(ref);
});
